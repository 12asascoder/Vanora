from app.services import identify as svc
from app.sources.base import IdentifyCandidate
from app.sources.plant_id import parse_is_plant

IMAGE = b"\xff\xd8" + b"\x80" * 20_000


def _stub(monkeypatch, plantnet_hits, plant_id_hits, is_plant=(True, 0.99)):
    class FakeNet:
        def available(self):
            return True

        def identify(self, _):
            return plantnet_hits

    class FakeId:
        last_is_plant = None

        def available(self):
            return True

        def identify(self, _):
            self.last_is_plant = is_plant
            return plant_id_hits

    monkeypatch.setattr(svc, "PlantNetAdapter", FakeNet)
    monkeypatch.setattr(svc, "PlantIdAdapter", FakeId)


def _hit(name, sci, conf, src):
    return IdentifyCandidate(common_name=name, scientific_name=sci, confidence=conf, source_id=src)


def test_parse_is_plant():
    assert parse_is_plant({"result": {"is_plant": {"probability": 0.2, "binary": False}}}) == (False, 0.2)
    assert parse_is_plant({"result": {"is_plant": {"probability": 0.9}}}) == (True, 0.9)
    assert parse_is_plant({"result": {}}) is None


def test_not_a_plant_abstains(monkeypatch):
    _stub(monkeypatch, [], [_hit("Rose", "Rosa", 0.3, "plant_id")], is_plant=(False, 0.04))
    res = svc.run_identify(IMAGE)
    assert res.is_plant is False and res.abstain and res.hits == []


def test_agreement_is_high_disagreement_is_lower(monkeypatch):
    _stub(
        monkeypatch,
        [_hit("Petunia", "Petunia x atkinsiana", 0.7, "plantnet")],
        [_hit("Petunia", "Petunia x atkinsiana", 0.7, "plant_id")],
    )
    agree = svc.run_identify(IMAGE)
    assert agree.is_plant is True and agree.band == "high" and agree.hits[0].common_name == "Petunia"

    _stub(
        monkeypatch,
        [_hit("Petunia", "Petunia x atkinsiana", 0.7, "plantnet")],
        [_hit("Grape", "Vitis vinifera", 0.7, "plant_id")],
    )
    disagree = svc.run_identify(IMAGE)
    assert disagree.hits[0].confidence < agree.hits[0].confidence
    assert disagree.band != "high"
