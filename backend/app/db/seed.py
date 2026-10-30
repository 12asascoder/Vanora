"""Seed knowledge tables. Prints SQL upserts for Supabase."""

from app.db.knowledge import DISEASES, SPECIES


def main() -> None:
    print("-- species")
    for key, value in SPECIES.items():
        print(
            "insert into species (id, common_name, scientific_name, source) values ("
            f"'{key}', '{value['common']}', '{value['scientific']}', 'SOURCES.md'"
            ") on conflict (id) do nothing;"
        )
    print("-- diseases + treatments")
    for key, value in DISEASES.items():
        summary = value["summary"].replace("'", "''")
        print(
            "insert into diseases (id, name, severity, summary, source) values ("
            f"'{key}', '{value['name']}', '{value['severity']}', '{summary}', 'UC IPM / RHS'"
            ") on conflict (id) do nothing;"
        )
        for step in value["steps"]:
            detail = step.detail.replace("'", "''")
            print(
                "insert into treatments (disease_id, title, detail, step_order) values ("
                f"'{key}', '{step.title}', '{detail}', {step.order});"
            )


if __name__ == "__main__":
    main()
