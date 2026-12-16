import Foundation
#if canImport(AppKit)
import AppKit
#endif
#if canImport(UIKit)
import UIKit
#endif
#if canImport(SwiftUI)
import SwiftUI
#endif
#if canImport(DeveloperToolsSupport)
import DeveloperToolsSupport
#endif

#if SWIFT_PACKAGE
private let resourceBundle = Foundation.Bundle.module
#else
private class ResourceBundleClass {}
private let resourceBundle = Foundation.Bundle(for: ResourceBundleClass.self)
#endif

// MARK: - Color Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ColorResource {

    /// The "AccentColor" asset catalog color resource.
    static let accent = DeveloperToolsSupport.ColorResource(name: "AccentColor", bundle: resourceBundle)

    /// The "LaunchBackground" asset catalog color resource.
    static let launchBackground = DeveloperToolsSupport.ColorResource(name: "LaunchBackground", bundle: resourceBundle)

    /// The "PlantPotCream" asset catalog color resource.
    static let plantPotCream = DeveloperToolsSupport.ColorResource(name: "PlantPotCream", bundle: resourceBundle)

}

// MARK: - Image Symbols -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension DeveloperToolsSupport.ImageResource {

    /// The "LaunchLogo" asset catalog image resource.
    static let launchLogo = DeveloperToolsSupport.ImageResource(name: "LaunchLogo", bundle: resourceBundle)

    /// The "PlantLogo" asset catalog image resource.
    static let plantLogo = DeveloperToolsSupport.ImageResource(name: "PlantLogo", bundle: resourceBundle)

    /// The "PlantPotGardenLaunch" asset catalog image resource.
    static let plantPotGardenLaunch = DeveloperToolsSupport.ImageResource(name: "PlantPotGardenLaunch", bundle: resourceBundle)

    /// The "art-leaves" asset catalog image resource.
    static let artLeaves = DeveloperToolsSupport.ImageResource(name: "art-leaves", bundle: resourceBundle)

    /// The "art-pile" asset catalog image resource.
    static let artPile = DeveloperToolsSupport.ImageResource(name: "art-pile", bundle: resourceBundle)

    /// The "art-wash" asset catalog image resource.
    static let artWash = DeveloperToolsSupport.ImageResource(name: "art-wash", bundle: resourceBundle)

    /// The "art-worms" asset catalog image resource.
    static let artWorms = DeveloperToolsSupport.ImageResource(name: "art-worms", bundle: resourceBundle)

    /// The "begin-plant-new" asset catalog image resource.
    static let beginPlantNew = DeveloperToolsSupport.ImageResource(name: "begin-plant-new", bundle: resourceBundle)

    /// The "begin-plants-have" asset catalog image resource.
    static let beginPlantsHave = DeveloperToolsSupport.ImageResource(name: "begin-plants-have", bundle: resourceBundle)

    /// The "garden-back" asset catalog image resource.
    static let gardenBack = DeveloperToolsSupport.ImageResource(name: "garden-back", bundle: resourceBundle)

    /// The "garden-clinic-stall" asset catalog image resource.
    static let gardenClinicStall = DeveloperToolsSupport.ImageResource(name: "garden-clinic-stall", bundle: resourceBundle)

    /// The "garden-cloud" asset catalog image resource.
    static let gardenCloud = DeveloperToolsSupport.ImageResource(name: "garden-cloud", bundle: resourceBundle)

    /// The "garden-compost-station" asset catalog image resource.
    static let gardenCompostStation = DeveloperToolsSupport.ImageResource(name: "garden-compost-station", bundle: resourceBundle)

    /// The "garden-fence-tile" asset catalog image resource.
    static let gardenFenceTile = DeveloperToolsSupport.ImageResource(name: "garden-fence-tile", bundle: resourceBundle)

    /// The "garden-front" asset catalog image resource.
    static let gardenFront = DeveloperToolsSupport.ImageResource(name: "garden-front", bundle: resourceBundle)

    /// The "garden-front-lower" asset catalog image resource.
    static let gardenFrontLower = DeveloperToolsSupport.ImageResource(name: "garden-front-lower", bundle: resourceBundle)

    /// The "garden-front-upper" asset catalog image resource.
    static let gardenFrontUpper = DeveloperToolsSupport.ImageResource(name: "garden-front-upper", bundle: resourceBundle)

    /// The "garden-gardener" asset catalog image resource.
    static let gardenGardener = DeveloperToolsSupport.ImageResource(name: "garden-gardener", bundle: resourceBundle)

    /// The "garden-gardener-basket" asset catalog image resource.
    static let gardenGardenerBasket = DeveloperToolsSupport.ImageResource(name: "garden-gardener-basket", bundle: resourceBundle)

    /// The "garden-gardener-female" asset catalog image resource.
    static let gardenGardenerFemale = DeveloperToolsSupport.ImageResource(name: "garden-gardener-female", bundle: resourceBundle)

    /// The "garden-ground-lower" asset catalog image resource.
    static let gardenGroundLower = DeveloperToolsSupport.ImageResource(name: "garden-ground-lower", bundle: resourceBundle)

    /// The "garden-ground-row" asset catalog image resource.
    static let gardenGroundRow = DeveloperToolsSupport.ImageResource(name: "garden-ground-row", bundle: resourceBundle)

    /// The "garden-ground-upper" asset catalog image resource.
    static let gardenGroundUpper = DeveloperToolsSupport.ImageResource(name: "garden-ground-upper", bundle: resourceBundle)

    /// The "garden-mid" asset catalog image resource.
    static let gardenMid = DeveloperToolsSupport.ImageResource(name: "garden-mid", bundle: resourceBundle)

    /// The "garden-mid-lower" asset catalog image resource.
    static let gardenMidLower = DeveloperToolsSupport.ImageResource(name: "garden-mid-lower", bundle: resourceBundle)

    /// The "garden-mid-row" asset catalog image resource.
    static let gardenMidRow = DeveloperToolsSupport.ImageResource(name: "garden-mid-row", bundle: resourceBundle)

    /// The "garden-mid-upper" asset catalog image resource.
    static let gardenMidUpper = DeveloperToolsSupport.ImageResource(name: "garden-mid-upper", bundle: resourceBundle)

    /// The "garden-path-tile" asset catalog image resource.
    static let gardenPathTile = DeveloperToolsSupport.ImageResource(name: "garden-path-tile", bundle: resourceBundle)

    /// The "garden-path-upper" asset catalog image resource.
    static let gardenPathUpper = DeveloperToolsSupport.ImageResource(name: "garden-path-upper", bundle: resourceBundle)

    /// The "garden-potted" asset catalog image resource.
    static let gardenPotted = DeveloperToolsSupport.ImageResource(name: "garden-potted", bundle: resourceBundle)

    /// The "garden-station-props" asset catalog image resource.
    static let gardenStationProps = DeveloperToolsSupport.ImageResource(name: "garden-station-props", bundle: resourceBundle)

    /// The "garden-tree1" asset catalog image resource.
    static let gardenTree1 = DeveloperToolsSupport.ImageResource(name: "garden-tree1", bundle: resourceBundle)

    /// The "garden-tree2" asset catalog image resource.
    static let gardenTree2 = DeveloperToolsSupport.ImageResource(name: "garden-tree2", bundle: resourceBundle)

    /// The "garden-tree3" asset catalog image resource.
    static let gardenTree3 = DeveloperToolsSupport.ImageResource(name: "garden-tree3", bundle: resourceBundle)

    /// The "garden-tree4" asset catalog image resource.
    static let gardenTree4 = DeveloperToolsSupport.ImageResource(name: "garden-tree4", bundle: resourceBundle)

    /// The "ingredient-banana" asset catalog image resource.
    static let ingredientBanana = DeveloperToolsSupport.ImageResource(name: "ingredient-banana", bundle: resourceBundle)

    /// The "ingredient-eggshell" asset catalog image resource.
    static let ingredientEggshell = DeveloperToolsSupport.ImageResource(name: "ingredient-eggshell", bundle: resourceBundle)

    /// The "ingredient-onion" asset catalog image resource.
    static let ingredientOnion = DeveloperToolsSupport.ImageResource(name: "ingredient-onion", bundle: resourceBundle)

    /// The "ingredient-rice" asset catalog image resource.
    static let ingredientRice = DeveloperToolsSupport.ImageResource(name: "ingredient-rice", bundle: resourceBundle)

    /// The "jar-banana" asset catalog image resource.
    static let jarBanana = DeveloperToolsSupport.ImageResource(name: "jar-banana", bundle: resourceBundle)

    /// The "jar-eggshell" asset catalog image resource.
    static let jarEggshell = DeveloperToolsSupport.ImageResource(name: "jar-eggshell", bundle: resourceBundle)

    /// The "jar-onion" asset catalog image resource.
    static let jarOnion = DeveloperToolsSupport.ImageResource(name: "jar-onion", bundle: resourceBundle)

    /// The "jar-rice" asset catalog image resource.
    static let jarRice = DeveloperToolsSupport.ImageResource(name: "jar-rice", bundle: resourceBundle)

    /// The "photo-abelmoschus-esculentus" asset catalog image resource.
    static let photoAbelmoschusEsculentus = DeveloperToolsSupport.ImageResource(name: "photo-abelmoschus-esculentus", bundle: resourceBundle)

    /// The "photo-acer-palmatum" asset catalog image resource.
    static let photoAcerPalmatum = DeveloperToolsSupport.ImageResource(name: "photo-acer-palmatum", bundle: resourceBundle)

    /// The "photo-acer-platanoides" asset catalog image resource.
    static let photoAcerPlatanoides = DeveloperToolsSupport.ImageResource(name: "photo-acer-platanoides", bundle: resourceBundle)

    /// The "photo-acer-rubrum" asset catalog image resource.
    static let photoAcerRubrum = DeveloperToolsSupport.ImageResource(name: "photo-acer-rubrum", bundle: resourceBundle)

    /// The "photo-acer-saccharum" asset catalog image resource.
    static let photoAcerSaccharum = DeveloperToolsSupport.ImageResource(name: "photo-acer-saccharum", bundle: resourceBundle)

    /// The "photo-achillea-millefolium" asset catalog image resource.
    static let photoAchilleaMillefolium = DeveloperToolsSupport.ImageResource(name: "photo-achillea-millefolium", bundle: resourceBundle)

    /// The "photo-actinidia-chinensis" asset catalog image resource.
    static let photoActinidiaChinensis = DeveloperToolsSupport.ImageResource(name: "photo-actinidia-chinensis", bundle: resourceBundle)

    /// The "photo-actinidia-deliciosa" asset catalog image resource.
    static let photoActinidiaDeliciosa = DeveloperToolsSupport.ImageResource(name: "photo-actinidia-deliciosa", bundle: resourceBundle)

    /// The "photo-adenium-obesum" asset catalog image resource.
    static let photoAdeniumObesum = DeveloperToolsSupport.ImageResource(name: "photo-adenium-obesum", bundle: resourceBundle)

    /// The "photo-adiantum-raddianum" asset catalog image resource.
    static let photoAdiantumRaddianum = DeveloperToolsSupport.ImageResource(name: "photo-adiantum-raddianum", bundle: resourceBundle)

    /// The "photo-aechmea-fasciata" asset catalog image resource.
    static let photoAechmeaFasciata = DeveloperToolsSupport.ImageResource(name: "photo-aechmea-fasciata", bundle: resourceBundle)

    /// The "photo-african-violet" asset catalog image resource.
    static let photoAfricanViolet = DeveloperToolsSupport.ImageResource(name: "photo-african-violet", bundle: resourceBundle)

    /// The "photo-agave" asset catalog image resource.
    static let photoAgave = DeveloperToolsSupport.ImageResource(name: "photo-agave", bundle: resourceBundle)

    /// The "photo-agave-amica" asset catalog image resource.
    static let photoAgaveAmica = DeveloperToolsSupport.ImageResource(name: "photo-agave-amica", bundle: resourceBundle)

    /// The "photo-aglaonema" asset catalog image resource.
    static let photoAglaonema = DeveloperToolsSupport.ImageResource(name: "photo-aglaonema", bundle: resourceBundle)

    /// The "photo-aglaonema-commutatum" asset catalog image resource.
    static let photoAglaonemaCommutatum = DeveloperToolsSupport.ImageResource(name: "photo-aglaonema-commutatum", bundle: resourceBundle)

    /// The "photo-aglaonema-costatum" asset catalog image resource.
    static let photoAglaonemaCostatum = DeveloperToolsSupport.ImageResource(name: "photo-aglaonema-costatum", bundle: resourceBundle)

    /// The "photo-air-plants" asset catalog image resource.
    static let photoAirPlants = DeveloperToolsSupport.ImageResource(name: "photo-air-plants", bundle: resourceBundle)

    /// The "photo-alcea-rosea" asset catalog image resource.
    static let photoAlceaRosea = DeveloperToolsSupport.ImageResource(name: "photo-alcea-rosea", bundle: resourceBundle)

    /// The "photo-allium-cepa" asset catalog image resource.
    static let photoAlliumCepa = DeveloperToolsSupport.ImageResource(name: "photo-allium-cepa", bundle: resourceBundle)

    /// The "photo-allium-fistulosum" asset catalog image resource.
    static let photoAlliumFistulosum = DeveloperToolsSupport.ImageResource(name: "photo-allium-fistulosum", bundle: resourceBundle)

    /// The "photo-allium-porrum" asset catalog image resource.
    static let photoAlliumPorrum = DeveloperToolsSupport.ImageResource(name: "photo-allium-porrum", bundle: resourceBundle)

    /// The "photo-allium-sativum" asset catalog image resource.
    static let photoAlliumSativum = DeveloperToolsSupport.ImageResource(name: "photo-allium-sativum", bundle: resourceBundle)

    /// The "photo-allium-schoenoprasum" asset catalog image resource.
    static let photoAlliumSchoenoprasum = DeveloperToolsSupport.ImageResource(name: "photo-allium-schoenoprasum", bundle: resourceBundle)

    /// The "photo-allium-tuberosum" asset catalog image resource.
    static let photoAlliumTuberosum = DeveloperToolsSupport.ImageResource(name: "photo-allium-tuberosum", bundle: resourceBundle)

    /// The "photo-alocasia" asset catalog image resource.
    static let photoAlocasia = DeveloperToolsSupport.ImageResource(name: "photo-alocasia", bundle: resourceBundle)

    /// The "photo-alocasia-amazonica" asset catalog image resource.
    static let photoAlocasiaAmazonica = DeveloperToolsSupport.ImageResource(name: "photo-alocasia-amazonica", bundle: resourceBundle)

    /// The "photo-alocasia-cuprea" asset catalog image resource.
    static let photoAlocasiaCuprea = DeveloperToolsSupport.ImageResource(name: "photo-alocasia-cuprea", bundle: resourceBundle)

    /// The "photo-alocasia-macrorrhizos" asset catalog image resource.
    static let photoAlocasiaMacrorrhizos = DeveloperToolsSupport.ImageResource(name: "photo-alocasia-macrorrhizos", bundle: resourceBundle)

    /// The "photo-alocasia-odora" asset catalog image resource.
    static let photoAlocasiaOdora = DeveloperToolsSupport.ImageResource(name: "photo-alocasia-odora", bundle: resourceBundle)

    /// The "photo-alocasia-zebrina" asset catalog image resource.
    static let photoAlocasiaZebrina = DeveloperToolsSupport.ImageResource(name: "photo-alocasia-zebrina", bundle: resourceBundle)

    /// The "photo-aloe-vera" asset catalog image resource.
    static let photoAloeVera = DeveloperToolsSupport.ImageResource(name: "photo-aloe-vera", bundle: resourceBundle)

    /// The "photo-alternanthera" asset catalog image resource.
    static let photoAlternanthera = DeveloperToolsSupport.ImageResource(name: "photo-alternanthera", bundle: resourceBundle)

    /// The "photo-amaranthus-caudatus" asset catalog image resource.
    static let photoAmaranthusCaudatus = DeveloperToolsSupport.ImageResource(name: "photo-amaranthus-caudatus", bundle: resourceBundle)

    /// The "photo-amaranthus-cruentus" asset catalog image resource.
    static let photoAmaranthusCruentus = DeveloperToolsSupport.ImageResource(name: "photo-amaranthus-cruentus", bundle: resourceBundle)

    /// The "photo-amaranthus-tricolor" asset catalog image resource.
    static let photoAmaranthusTricolor = DeveloperToolsSupport.ImageResource(name: "photo-amaranthus-tricolor", bundle: resourceBundle)

    /// The "photo-amaryllis" asset catalog image resource.
    static let photoAmaryllis = DeveloperToolsSupport.ImageResource(name: "photo-amaryllis", bundle: resourceBundle)

    /// The "photo-ananas-comosus" asset catalog image resource.
    static let photoAnanasComosus = DeveloperToolsSupport.ImageResource(name: "photo-ananas-comosus", bundle: resourceBundle)

    /// The "photo-anethum-graveolens" asset catalog image resource.
    static let photoAnethumGraveolens = DeveloperToolsSupport.ImageResource(name: "photo-anethum-graveolens", bundle: resourceBundle)

    /// The "photo-annona-squamosa" asset catalog image resource.
    static let photoAnnonaSquamosa = DeveloperToolsSupport.ImageResource(name: "photo-annona-squamosa", bundle: resourceBundle)

    /// The "photo-anthurium-andraeanum" asset catalog image resource.
    static let photoAnthuriumAndraeanum = DeveloperToolsSupport.ImageResource(name: "photo-anthurium-andraeanum", bundle: resourceBundle)

    /// The "photo-anthurium-clarinervium" asset catalog image resource.
    static let photoAnthuriumClarinervium = DeveloperToolsSupport.ImageResource(name: "photo-anthurium-clarinervium", bundle: resourceBundle)

    /// The "photo-anthurium-crystallinum" asset catalog image resource.
    static let photoAnthuriumCrystallinum = DeveloperToolsSupport.ImageResource(name: "photo-anthurium-crystallinum", bundle: resourceBundle)

    /// The "photo-anthurium-scherzerianum" asset catalog image resource.
    static let photoAnthuriumScherzerianum = DeveloperToolsSupport.ImageResource(name: "photo-anthurium-scherzerianum", bundle: resourceBundle)

    /// The "photo-antirrhinum-majus" asset catalog image resource.
    static let photoAntirrhinumMajus = DeveloperToolsSupport.ImageResource(name: "photo-antirrhinum-majus", bundle: resourceBundle)

    /// The "photo-apium-graveolens" asset catalog image resource.
    static let photoApiumGraveolens = DeveloperToolsSupport.ImageResource(name: "photo-apium-graveolens", bundle: resourceBundle)

    /// The "photo-arnica-montana" asset catalog image resource.
    static let photoArnicaMontana = DeveloperToolsSupport.ImageResource(name: "photo-arnica-montana", bundle: resourceBundle)

    /// The "photo-artocarpus-heterophyllus" asset catalog image resource.
    static let photoArtocarpusHeterophyllus = DeveloperToolsSupport.ImageResource(name: "photo-artocarpus-heterophyllus", bundle: resourceBundle)

    /// The "photo-asparagus-officinalis" asset catalog image resource.
    static let photoAsparagusOfficinalis = DeveloperToolsSupport.ImageResource(name: "photo-asparagus-officinalis", bundle: resourceBundle)

    /// The "photo-asparagus-setaceus" asset catalog image resource.
    static let photoAsparagusSetaceus = DeveloperToolsSupport.ImageResource(name: "photo-asparagus-setaceus", bundle: resourceBundle)

    /// The "photo-aspidistra-elatior" asset catalog image resource.
    static let photoAspidistraElatior = DeveloperToolsSupport.ImageResource(name: "photo-aspidistra-elatior", bundle: resourceBundle)

    /// The "photo-asplenium-antiquum" asset catalog image resource.
    static let photoAspleniumAntiquum = DeveloperToolsSupport.ImageResource(name: "photo-asplenium-antiquum", bundle: resourceBundle)

    /// The "photo-asplenium-nidus" asset catalog image resource.
    static let photoAspleniumNidus = DeveloperToolsSupport.ImageResource(name: "photo-asplenium-nidus", bundle: resourceBundle)

    /// The "photo-azadirachta-indica" asset catalog image resource.
    static let photoAzadirachtaIndica = DeveloperToolsSupport.ImageResource(name: "photo-azadirachta-indica", bundle: resourceBundle)

    /// The "photo-bacopa-monnieri" asset catalog image resource.
    static let photoBacopaMonnieri = DeveloperToolsSupport.ImageResource(name: "photo-bacopa-monnieri", bundle: resourceBundle)

    /// The "photo-bambusa-multiplex" asset catalog image resource.
    static let photoBambusaMultiplex = DeveloperToolsSupport.ImageResource(name: "photo-bambusa-multiplex", bundle: resourceBundle)

    /// The "photo-bambusa-vulgaris" asset catalog image resource.
    static let photoBambusaVulgaris = DeveloperToolsSupport.ImageResource(name: "photo-bambusa-vulgaris", bundle: resourceBundle)

    /// The "photo-basella-alba" asset catalog image resource.
    static let photoBasellaAlba = DeveloperToolsSupport.ImageResource(name: "photo-basella-alba", bundle: resourceBundle)

    /// The "photo-beans" asset catalog image resource.
    static let photoBeans = DeveloperToolsSupport.ImageResource(name: "photo-beans", bundle: resourceBundle)

    /// The "photo-beaucarnea-recurvata" asset catalog image resource.
    static let photoBeaucarneaRecurvata = DeveloperToolsSupport.ImageResource(name: "photo-beaucarnea-recurvata", bundle: resourceBundle)

    /// The "photo-begonia" asset catalog image resource.
    static let photoBegonia = DeveloperToolsSupport.ImageResource(name: "photo-begonia", bundle: resourceBundle)

    /// The "photo-begonia-coccinea" asset catalog image resource.
    static let photoBegoniaCoccinea = DeveloperToolsSupport.ImageResource(name: "photo-begonia-coccinea", bundle: resourceBundle)

    /// The "photo-begonia-cucullata" asset catalog image resource.
    static let photoBegoniaCucullata = DeveloperToolsSupport.ImageResource(name: "photo-begonia-cucullata", bundle: resourceBundle)

    /// The "photo-begonia-grandis" asset catalog image resource.
    static let photoBegoniaGrandis = DeveloperToolsSupport.ImageResource(name: "photo-begonia-grandis", bundle: resourceBundle)

    /// The "photo-begonia-maculata" asset catalog image resource.
    static let photoBegoniaMaculata = DeveloperToolsSupport.ImageResource(name: "photo-begonia-maculata", bundle: resourceBundle)

    /// The "photo-begonia-masoniana" asset catalog image resource.
    static let photoBegoniaMasoniana = DeveloperToolsSupport.ImageResource(name: "photo-begonia-masoniana", bundle: resourceBundle)

    /// The "photo-begonia-rex" asset catalog image resource.
    static let photoBegoniaRex = DeveloperToolsSupport.ImageResource(name: "photo-begonia-rex", bundle: resourceBundle)

    /// The "photo-begonia-rex-cultorum" asset catalog image resource.
    static let photoBegoniaRexCultorum = DeveloperToolsSupport.ImageResource(name: "photo-begonia-rex-cultorum", bundle: resourceBundle)

    /// The "photo-begonia-semperflorens" asset catalog image resource.
    static let photoBegoniaSemperflorens = DeveloperToolsSupport.ImageResource(name: "photo-begonia-semperflorens", bundle: resourceBundle)

    /// The "photo-beta-vulgaris" asset catalog image resource.
    static let photoBetaVulgaris = DeveloperToolsSupport.ImageResource(name: "photo-beta-vulgaris", bundle: resourceBundle)

    /// The "photo-bonsai" asset catalog image resource.
    static let photoBonsai = DeveloperToolsSupport.ImageResource(name: "photo-bonsai", bundle: resourceBundle)

    /// The "photo-bougainvillea-glabra" asset catalog image resource.
    static let photoBougainvilleaGlabra = DeveloperToolsSupport.ImageResource(name: "photo-bougainvillea-glabra", bundle: resourceBundle)

    /// The "photo-bougainvillea-spectabilis" asset catalog image resource.
    static let photoBougainvilleaSpectabilis = DeveloperToolsSupport.ImageResource(name: "photo-bougainvillea-spectabilis", bundle: resourceBundle)

    /// The "photo-brassica-juncea" asset catalog image resource.
    static let photoBrassicaJuncea = DeveloperToolsSupport.ImageResource(name: "photo-brassica-juncea", bundle: resourceBundle)

    /// The "photo-brassica-napus" asset catalog image resource.
    static let photoBrassicaNapus = DeveloperToolsSupport.ImageResource(name: "photo-brassica-napus", bundle: resourceBundle)

    /// The "photo-brassica-oleracea" asset catalog image resource.
    static let photoBrassicaOleracea = DeveloperToolsSupport.ImageResource(name: "photo-brassica-oleracea", bundle: resourceBundle)

    /// The "photo-brassica-rapa" asset catalog image resource.
    static let photoBrassicaRapa = DeveloperToolsSupport.ImageResource(name: "photo-brassica-rapa", bundle: resourceBundle)

    /// The "photo-brassica-spp" asset catalog image resource.
    static let photoBrassicaSpp = DeveloperToolsSupport.ImageResource(name: "photo-brassica-spp", bundle: resourceBundle)

    /// The "photo-buxus-microphylla" asset catalog image resource.
    static let photoBuxusMicrophylla = DeveloperToolsSupport.ImageResource(name: "photo-buxus-microphylla", bundle: resourceBundle)

    /// The "photo-buxus-sempervirens" asset catalog image resource.
    static let photoBuxusSempervirens = DeveloperToolsSupport.ImageResource(name: "photo-buxus-sempervirens", bundle: resourceBundle)

    /// The "photo-cabbage" asset catalog image resource.
    static let photoCabbage = DeveloperToolsSupport.ImageResource(name: "photo-cabbage", bundle: resourceBundle)

    /// The "photo-cactus" asset catalog image resource.
    static let photoCactus = DeveloperToolsSupport.ImageResource(name: "photo-cactus", bundle: resourceBundle)

    /// The "photo-caladium-bicolor" asset catalog image resource.
    static let photoCaladiumBicolor = DeveloperToolsSupport.ImageResource(name: "photo-caladium-bicolor", bundle: resourceBundle)

    /// The "photo-calathea-orbifolia" asset catalog image resource.
    static let photoCalatheaOrbifolia = DeveloperToolsSupport.ImageResource(name: "photo-calathea-orbifolia", bundle: resourceBundle)

    /// The "photo-calathea-ornata" asset catalog image resource.
    static let photoCalatheaOrnata = DeveloperToolsSupport.ImageResource(name: "photo-calathea-ornata", bundle: resourceBundle)

    /// The "photo-calathea-veitchiana" asset catalog image resource.
    static let photoCalatheaVeitchiana = DeveloperToolsSupport.ImageResource(name: "photo-calathea-veitchiana", bundle: resourceBundle)

    /// The "photo-calendula-officinalis" asset catalog image resource.
    static let photoCalendulaOfficinalis = DeveloperToolsSupport.ImageResource(name: "photo-calendula-officinalis", bundle: resourceBundle)

    /// The "photo-camellia-japonica" asset catalog image resource.
    static let photoCamelliaJaponica = DeveloperToolsSupport.ImageResource(name: "photo-camellia-japonica", bundle: resourceBundle)

    /// The "photo-camellia-sasanqua" asset catalog image resource.
    static let photoCamelliaSasanqua = DeveloperToolsSupport.ImageResource(name: "photo-camellia-sasanqua", bundle: resourceBundle)

    /// The "photo-camellia-sinensis" asset catalog image resource.
    static let photoCamelliaSinensis = DeveloperToolsSupport.ImageResource(name: "photo-camellia-sinensis", bundle: resourceBundle)

    /// The "photo-canna-flaccida" asset catalog image resource.
    static let photoCannaFlaccida = DeveloperToolsSupport.ImageResource(name: "photo-canna-flaccida", bundle: resourceBundle)

    /// The "photo-canna-generalis" asset catalog image resource.
    static let photoCannaGeneralis = DeveloperToolsSupport.ImageResource(name: "photo-canna-generalis", bundle: resourceBundle)

    /// The "photo-canna-glauca" asset catalog image resource.
    static let photoCannaGlauca = DeveloperToolsSupport.ImageResource(name: "photo-canna-glauca", bundle: resourceBundle)

    /// The "photo-canna-indica" asset catalog image resource.
    static let photoCannaIndica = DeveloperToolsSupport.ImageResource(name: "photo-canna-indica", bundle: resourceBundle)

    /// The "photo-capsicum" asset catalog image resource.
    static let photoCapsicum = DeveloperToolsSupport.ImageResource(name: "photo-capsicum", bundle: resourceBundle)

    /// The "photo-capsicum-annuum" asset catalog image resource.
    static let photoCapsicumAnnuum = DeveloperToolsSupport.ImageResource(name: "photo-capsicum-annuum", bundle: resourceBundle)

    /// The "photo-capsicum-baccatum" asset catalog image resource.
    static let photoCapsicumBaccatum = DeveloperToolsSupport.ImageResource(name: "photo-capsicum-baccatum", bundle: resourceBundle)

    /// The "photo-capsicum-chinense" asset catalog image resource.
    static let photoCapsicumChinense = DeveloperToolsSupport.ImageResource(name: "photo-capsicum-chinense", bundle: resourceBundle)

    /// The "photo-capsicum-frutescens" asset catalog image resource.
    static let photoCapsicumFrutescens = DeveloperToolsSupport.ImageResource(name: "photo-capsicum-frutescens", bundle: resourceBundle)

    /// The "photo-carex-comans" asset catalog image resource.
    static let photoCarexComans = DeveloperToolsSupport.ImageResource(name: "photo-carex-comans", bundle: resourceBundle)

    /// The "photo-carex-oshimensis" asset catalog image resource.
    static let photoCarexOshimensis = DeveloperToolsSupport.ImageResource(name: "photo-carex-oshimensis", bundle: resourceBundle)

    /// The "photo-carex-pensylvanica" asset catalog image resource.
    static let photoCarexPensylvanica = DeveloperToolsSupport.ImageResource(name: "photo-carex-pensylvanica", bundle: resourceBundle)

    /// The "photo-carica-papaya" asset catalog image resource.
    static let photoCaricaPapaya = DeveloperToolsSupport.ImageResource(name: "photo-carica-papaya", bundle: resourceBundle)

    /// The "photo-carmona-retusa" asset catalog image resource.
    static let photoCarmonaRetusa = DeveloperToolsSupport.ImageResource(name: "photo-carmona-retusa", bundle: resourceBundle)

    /// The "photo-cassia-fistula" asset catalog image resource.
    static let photoCassiaFistula = DeveloperToolsSupport.ImageResource(name: "photo-cassia-fistula", bundle: resourceBundle)

    /// The "photo-catharanthus-roseus" asset catalog image resource.
    static let photoCatharanthusRoseus = DeveloperToolsSupport.ImageResource(name: "photo-catharanthus-roseus", bundle: resourceBundle)

    /// The "photo-catnip" asset catalog image resource.
    static let photoCatnip = DeveloperToolsSupport.ImageResource(name: "photo-catnip", bundle: resourceBundle)

    /// The "photo-cauliflower" asset catalog image resource.
    static let photoCauliflower = DeveloperToolsSupport.ImageResource(name: "photo-cauliflower", bundle: resourceBundle)

    /// The "photo-celosia-argentea" asset catalog image resource.
    static let photoCelosiaArgentea = DeveloperToolsSupport.ImageResource(name: "photo-celosia-argentea", bundle: resourceBundle)

    /// The "photo-cenchrus-alopecuroides" asset catalog image resource.
    static let photoCenchrusAlopecuroides = DeveloperToolsSupport.ImageResource(name: "photo-cenchrus-alopecuroides", bundle: resourceBundle)

    /// The "photo-cenchrus-setaceus" asset catalog image resource.
    static let photoCenchrusSetaceus = DeveloperToolsSupport.ImageResource(name: "photo-cenchrus-setaceus", bundle: resourceBundle)

    /// The "photo-centella-asiatica" asset catalog image resource.
    static let photoCentellaAsiatica = DeveloperToolsSupport.ImageResource(name: "photo-centella-asiatica", bundle: resourceBundle)

    /// The "photo-ceropegia-woodii" asset catalog image resource.
    static let photoCeropegiaWoodii = DeveloperToolsSupport.ImageResource(name: "photo-ceropegia-woodii", bundle: resourceBundle)

    /// The "photo-cestrum-nocturnum" asset catalog image resource.
    static let photoCestrumNocturnum = DeveloperToolsSupport.ImageResource(name: "photo-cestrum-nocturnum", bundle: resourceBundle)

    /// The "photo-chamaedorea-elegans" asset catalog image resource.
    static let photoChamaedoreaElegans = DeveloperToolsSupport.ImageResource(name: "photo-chamaedorea-elegans", bundle: resourceBundle)

    /// The "photo-chamaedorea-seifrizii" asset catalog image resource.
    static let photoChamaedoreaSeifrizii = DeveloperToolsSupport.ImageResource(name: "photo-chamaedorea-seifrizii", bundle: resourceBundle)

    /// The "photo-chamaemelum-nobile" asset catalog image resource.
    static let photoChamaemelumNobile = DeveloperToolsSupport.ImageResource(name: "photo-chamaemelum-nobile", bundle: resourceBundle)

    /// The "photo-chives" asset catalog image resource.
    static let photoChives = DeveloperToolsSupport.ImageResource(name: "photo-chives", bundle: resourceBundle)

    /// The "photo-chlorophytum-comosum" asset catalog image resource.
    static let photoChlorophytumComosum = DeveloperToolsSupport.ImageResource(name: "photo-chlorophytum-comosum", bundle: resourceBundle)

    /// The "photo-chrysanthemum-indicum" asset catalog image resource.
    static let photoChrysanthemumIndicum = DeveloperToolsSupport.ImageResource(name: "photo-chrysanthemum-indicum", bundle: resourceBundle)

    /// The "photo-chrysanthemum-morifolium" asset catalog image resource.
    static let photoChrysanthemumMorifolium = DeveloperToolsSupport.ImageResource(name: "photo-chrysanthemum-morifolium", bundle: resourceBundle)

    /// The "photo-chrysopogon-zizanioides" asset catalog image resource.
    static let photoChrysopogonZizanioides = DeveloperToolsSupport.ImageResource(name: "photo-chrysopogon-zizanioides", bundle: resourceBundle)

    /// The "photo-citrus-aurantiifolia" asset catalog image resource.
    static let photoCitrusAurantiifolia = DeveloperToolsSupport.ImageResource(name: "photo-citrus-aurantiifolia", bundle: resourceBundle)

    /// The "photo-citrus-limon" asset catalog image resource.
    static let photoCitrusLimon = DeveloperToolsSupport.ImageResource(name: "photo-citrus-limon", bundle: resourceBundle)

    /// The "photo-citrus-microcarpa" asset catalog image resource.
    static let photoCitrusMicrocarpa = DeveloperToolsSupport.ImageResource(name: "photo-citrus-microcarpa", bundle: resourceBundle)

    /// The "photo-citrus-reticulata" asset catalog image resource.
    static let photoCitrusReticulata = DeveloperToolsSupport.ImageResource(name: "photo-citrus-reticulata", bundle: resourceBundle)

    /// The "photo-citrus-sinensis" asset catalog image resource.
    static let photoCitrusSinensis = DeveloperToolsSupport.ImageResource(name: "photo-citrus-sinensis", bundle: resourceBundle)

    /// The "photo-clematis-armandii" asset catalog image resource.
    static let photoClematisArmandii = DeveloperToolsSupport.ImageResource(name: "photo-clematis-armandii", bundle: resourceBundle)

    /// The "photo-clematis-florida" asset catalog image resource.
    static let photoClematisFlorida = DeveloperToolsSupport.ImageResource(name: "photo-clematis-florida", bundle: resourceBundle)

    /// The "photo-clematis-montana" asset catalog image resource.
    static let photoClematisMontana = DeveloperToolsSupport.ImageResource(name: "photo-clematis-montana", bundle: resourceBundle)

    /// The "photo-clematis-tangutica" asset catalog image resource.
    static let photoClematisTangutica = DeveloperToolsSupport.ImageResource(name: "photo-clematis-tangutica", bundle: resourceBundle)

    /// The "photo-clematis-vitalba" asset catalog image resource.
    static let photoClematisVitalba = DeveloperToolsSupport.ImageResource(name: "photo-clematis-vitalba", bundle: resourceBundle)

    /// The "photo-clerodendrum-thomsoniae" asset catalog image resource.
    static let photoClerodendrumThomsoniae = DeveloperToolsSupport.ImageResource(name: "photo-clerodendrum-thomsoniae", bundle: resourceBundle)

    /// The "photo-cocos-nucifera" asset catalog image resource.
    static let photoCocosNucifera = DeveloperToolsSupport.ImageResource(name: "photo-cocos-nucifera", bundle: resourceBundle)

    /// The "photo-codiaeum-variegatum" asset catalog image resource.
    static let photoCodiaeumVariegatum = DeveloperToolsSupport.ImageResource(name: "photo-codiaeum-variegatum", bundle: resourceBundle)

    /// The "photo-colocasia-esculenta" asset catalog image resource.
    static let photoColocasiaEsculenta = DeveloperToolsSupport.ImageResource(name: "photo-colocasia-esculenta", bundle: resourceBundle)

    /// The "photo-cordyline" asset catalog image resource.
    static let photoCordyline = DeveloperToolsSupport.ImageResource(name: "photo-cordyline", bundle: resourceBundle)

    /// The "photo-coriandrum-sativum" asset catalog image resource.
    static let photoCoriandrumSativum = DeveloperToolsSupport.ImageResource(name: "photo-coriandrum-sativum", bundle: resourceBundle)

    /// The "photo-cortaderia-selloana" asset catalog image resource.
    static let photoCortaderiaSelloana = DeveloperToolsSupport.ImageResource(name: "photo-cortaderia-selloana", bundle: resourceBundle)

    /// The "photo-cosmos-bipinnatus" asset catalog image resource.
    static let photoCosmosBipinnatus = DeveloperToolsSupport.ImageResource(name: "photo-cosmos-bipinnatus", bundle: resourceBundle)

    /// The "photo-cosmos-sulphureus" asset catalog image resource.
    static let photoCosmosSulphureus = DeveloperToolsSupport.ImageResource(name: "photo-cosmos-sulphureus", bundle: resourceBundle)

    /// The "photo-crassula-ovata" asset catalog image resource.
    static let photoCrassulaOvata = DeveloperToolsSupport.ImageResource(name: "photo-crassula-ovata", bundle: resourceBundle)

    /// The "photo-crassulaceae-mix" asset catalog image resource.
    static let photoCrassulaceaeMix = DeveloperToolsSupport.ImageResource(name: "photo-crassulaceae-mix", bundle: resourceBundle)

    /// The "photo-creeping-fig" asset catalog image resource.
    static let photoCreepingFig = DeveloperToolsSupport.ImageResource(name: "photo-creeping-fig", bundle: resourceBundle)

    /// The "photo-crossandra-infundibuliformis" asset catalog image resource.
    static let photoCrossandraInfundibuliformis = DeveloperToolsSupport.ImageResource(name: "photo-crossandra-infundibuliformis", bundle: resourceBundle)

    /// The "photo-cucumis-sativus" asset catalog image resource.
    static let photoCucumisSativus = DeveloperToolsSupport.ImageResource(name: "photo-cucumis-sativus", bundle: resourceBundle)

    /// The "photo-cucurbita-maxima" asset catalog image resource.
    static let photoCucurbitaMaxima = DeveloperToolsSupport.ImageResource(name: "photo-cucurbita-maxima", bundle: resourceBundle)

    /// The "photo-cucurbita-moschata" asset catalog image resource.
    static let photoCucurbitaMoschata = DeveloperToolsSupport.ImageResource(name: "photo-cucurbita-moschata", bundle: resourceBundle)

    /// The "photo-cucurbita-pepo" asset catalog image resource.
    static let photoCucurbitaPepo = DeveloperToolsSupport.ImageResource(name: "photo-cucurbita-pepo", bundle: resourceBundle)

    /// The "photo-cupressus-macrocarpa" asset catalog image resource.
    static let photoCupressusMacrocarpa = DeveloperToolsSupport.ImageResource(name: "photo-cupressus-macrocarpa", bundle: resourceBundle)

    /// The "photo-cupressus-sempervirens" asset catalog image resource.
    static let photoCupressusSempervirens = DeveloperToolsSupport.ImageResource(name: "photo-cupressus-sempervirens", bundle: resourceBundle)

    /// The "photo-curcuma-longa" asset catalog image resource.
    static let photoCurcumaLonga = DeveloperToolsSupport.ImageResource(name: "photo-curcuma-longa", bundle: resourceBundle)

    /// The "photo-curio-rowleyanus" asset catalog image resource.
    static let photoCurioRowleyanus = DeveloperToolsSupport.ImageResource(name: "photo-curio-rowleyanus", bundle: resourceBundle)

    /// The "photo-cycas-circinalis" asset catalog image resource.
    static let photoCycasCircinalis = DeveloperToolsSupport.ImageResource(name: "photo-cycas-circinalis", bundle: resourceBundle)

    /// The "photo-cycas-revoluta" asset catalog image resource.
    static let photoCycasRevoluta = DeveloperToolsSupport.ImageResource(name: "photo-cycas-revoluta", bundle: resourceBundle)

    /// The "photo-cyclamen" asset catalog image resource.
    static let photoCyclamen = DeveloperToolsSupport.ImageResource(name: "photo-cyclamen", bundle: resourceBundle)

    /// The "photo-cymbidium-ensifolium" asset catalog image resource.
    static let photoCymbidiumEnsifolium = DeveloperToolsSupport.ImageResource(name: "photo-cymbidium-ensifolium", bundle: resourceBundle)

    /// The "photo-cymbopogon-citratus" asset catalog image resource.
    static let photoCymbopogonCitratus = DeveloperToolsSupport.ImageResource(name: "photo-cymbopogon-citratus", bundle: resourceBundle)

    /// The "photo-cymbopogon-nardus" asset catalog image resource.
    static let photoCymbopogonNardus = DeveloperToolsSupport.ImageResource(name: "photo-cymbopogon-nardus", bundle: resourceBundle)

    /// The "photo-cynodon-dactylon" asset catalog image resource.
    static let photoCynodonDactylon = DeveloperToolsSupport.ImageResource(name: "photo-cynodon-dactylon", bundle: resourceBundle)

    /// The "photo-cyperus-papyrus" asset catalog image resource.
    static let photoCyperusPapyrus = DeveloperToolsSupport.ImageResource(name: "photo-cyperus-papyrus", bundle: resourceBundle)

    /// The "photo-dahlia-coccinea" asset catalog image resource.
    static let photoDahliaCoccinea = DeveloperToolsSupport.ImageResource(name: "photo-dahlia-coccinea", bundle: resourceBundle)

    /// The "photo-dahlia-imperialis" asset catalog image resource.
    static let photoDahliaImperialis = DeveloperToolsSupport.ImageResource(name: "photo-dahlia-imperialis", bundle: resourceBundle)

    /// The "photo-dahlia-pinnata" asset catalog image resource.
    static let photoDahliaPinnata = DeveloperToolsSupport.ImageResource(name: "photo-dahlia-pinnata", bundle: resourceBundle)

    /// The "photo-daucus-carota" asset catalog image resource.
    static let photoDaucusCarota = DeveloperToolsSupport.ImageResource(name: "photo-daucus-carota", bundle: resourceBundle)

    /// The "photo-delonix-regia" asset catalog image resource.
    static let photoDelonixRegia = DeveloperToolsSupport.ImageResource(name: "photo-delonix-regia", bundle: resourceBundle)

    /// The "photo-delphinium-elatum" asset catalog image resource.
    static let photoDelphiniumElatum = DeveloperToolsSupport.ImageResource(name: "photo-delphinium-elatum", bundle: resourceBundle)

    /// The "photo-dendrobium-nobile" asset catalog image resource.
    static let photoDendrobiumNobile = DeveloperToolsSupport.ImageResource(name: "photo-dendrobium-nobile", bundle: resourceBundle)

    /// The "photo-dendrocalamus-strictus" asset catalog image resource.
    static let photoDendrocalamusStrictus = DeveloperToolsSupport.ImageResource(name: "photo-dendrocalamus-strictus", bundle: resourceBundle)

    /// The "photo-dianthus-barbatus" asset catalog image resource.
    static let photoDianthusBarbatus = DeveloperToolsSupport.ImageResource(name: "photo-dianthus-barbatus", bundle: resourceBundle)

    /// The "photo-dianthus-caryophyllus" asset catalog image resource.
    static let photoDianthusCaryophyllus = DeveloperToolsSupport.ImageResource(name: "photo-dianthus-caryophyllus", bundle: resourceBundle)

    /// The "photo-dianthus-chinensis" asset catalog image resource.
    static let photoDianthusChinensis = DeveloperToolsSupport.ImageResource(name: "photo-dianthus-chinensis", bundle: resourceBundle)

    /// The "photo-dieffenbachia-amoena" asset catalog image resource.
    static let photoDieffenbachiaAmoena = DeveloperToolsSupport.ImageResource(name: "photo-dieffenbachia-amoena", bundle: resourceBundle)

    /// The "photo-dieffenbachia-seguine" asset catalog image resource.
    static let photoDieffenbachiaSeguine = DeveloperToolsSupport.ImageResource(name: "photo-dieffenbachia-seguine", bundle: resourceBundle)

    /// The "photo-digitalis-purpurea" asset catalog image resource.
    static let photoDigitalisPurpurea = DeveloperToolsSupport.ImageResource(name: "photo-digitalis-purpurea", bundle: resourceBundle)

    /// The "photo-dionaea-muscipula" asset catalog image resource.
    static let photoDionaeaMuscipula = DeveloperToolsSupport.ImageResource(name: "photo-dionaea-muscipula", bundle: resourceBundle)

    /// The "photo-dracaena-angolensis" asset catalog image resource.
    static let photoDracaenaAngolensis = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-angolensis", bundle: resourceBundle)

    /// The "photo-dracaena-deremensis" asset catalog image resource.
    static let photoDracaenaDeremensis = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-deremensis", bundle: resourceBundle)

    /// The "photo-dracaena-draco" asset catalog image resource.
    static let photoDracaenaDraco = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-draco", bundle: resourceBundle)

    /// The "photo-dracaena-fragrans" asset catalog image resource.
    static let photoDracaenaFragrans = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-fragrans", bundle: resourceBundle)

    /// The "photo-dracaena-marginata" asset catalog image resource.
    static let photoDracaenaMarginata = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-marginata", bundle: resourceBundle)

    /// The "photo-dracaena-reflexa" asset catalog image resource.
    static let photoDracaenaReflexa = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-reflexa", bundle: resourceBundle)

    /// The "photo-dracaena-sanderiana" asset catalog image resource.
    static let photoDracaenaSanderiana = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-sanderiana", bundle: resourceBundle)

    /// The "photo-dracaena-trifasciata" asset catalog image resource.
    static let photoDracaenaTrifasciata = DeveloperToolsSupport.ImageResource(name: "photo-dracaena-trifasciata", bundle: resourceBundle)

    /// The "photo-drosera-capensis" asset catalog image resource.
    static let photoDroseraCapensis = DeveloperToolsSupport.ImageResource(name: "photo-drosera-capensis", bundle: resourceBundle)

    /// The "photo-drosera-rotundifolia" asset catalog image resource.
    static let photoDroseraRotundifolia = DeveloperToolsSupport.ImageResource(name: "photo-drosera-rotundifolia", bundle: resourceBundle)

    /// The "photo-duranta" asset catalog image resource.
    static let photoDuranta = DeveloperToolsSupport.ImageResource(name: "photo-duranta", bundle: resourceBundle)

    /// The "photo-dypsis-lutescens" asset catalog image resource.
    static let photoDypsisLutescens = DeveloperToolsSupport.ImageResource(name: "photo-dypsis-lutescens", bundle: resourceBundle)

    /// The "photo-echeveria-agavoides" asset catalog image resource.
    static let photoEcheveriaAgavoides = DeveloperToolsSupport.ImageResource(name: "photo-echeveria-agavoides", bundle: resourceBundle)

    /// The "photo-echeveria-elegans" asset catalog image resource.
    static let photoEcheveriaElegans = DeveloperToolsSupport.ImageResource(name: "photo-echeveria-elegans", bundle: resourceBundle)

    /// The "photo-echeveria-pulvinata" asset catalog image resource.
    static let photoEcheveriaPulvinata = DeveloperToolsSupport.ImageResource(name: "photo-echeveria-pulvinata", bundle: resourceBundle)

    /// The "photo-echeveria-secunda" asset catalog image resource.
    static let photoEcheveriaSecunda = DeveloperToolsSupport.ImageResource(name: "photo-echeveria-secunda", bundle: resourceBundle)

    /// The "photo-echeveria-setosa" asset catalog image resource.
    static let photoEcheveriaSetosa = DeveloperToolsSupport.ImageResource(name: "photo-echeveria-setosa", bundle: resourceBundle)

    /// The "photo-echinacea-angustifolia" asset catalog image resource.
    static let photoEchinaceaAngustifolia = DeveloperToolsSupport.ImageResource(name: "photo-echinacea-angustifolia", bundle: resourceBundle)

    /// The "photo-echinacea-pallida" asset catalog image resource.
    static let photoEchinaceaPallida = DeveloperToolsSupport.ImageResource(name: "photo-echinacea-pallida", bundle: resourceBundle)

    /// The "photo-echinacea-purpurea" asset catalog image resource.
    static let photoEchinaceaPurpurea = DeveloperToolsSupport.ImageResource(name: "photo-echinacea-purpurea", bundle: resourceBundle)

    /// The "photo-echinocactus-grusonii" asset catalog image resource.
    static let photoEchinocactusGrusonii = DeveloperToolsSupport.ImageResource(name: "photo-echinocactus-grusonii", bundle: resourceBundle)

    /// The "photo-epipremnum-aureum" asset catalog image resource.
    static let photoEpipremnumAureum = DeveloperToolsSupport.ImageResource(name: "photo-epipremnum-aureum", bundle: resourceBundle)

    /// The "photo-eruca-vesicaria" asset catalog image resource.
    static let photoErucaVesicaria = DeveloperToolsSupport.ImageResource(name: "photo-eruca-vesicaria", bundle: resourceBundle)

    /// The "photo-fargesia-murielae" asset catalog image resource.
    static let photoFargesiaMurielae = DeveloperToolsSupport.ImageResource(name: "photo-fargesia-murielae", bundle: resourceBundle)

    /// The "photo-fennel" asset catalog image resource.
    static let photoFennel = DeveloperToolsSupport.ImageResource(name: "photo-fennel", bundle: resourceBundle)

    /// The "photo-ferocactus-cylindraceus" asset catalog image resource.
    static let photoFerocactusCylindraceus = DeveloperToolsSupport.ImageResource(name: "photo-ferocactus-cylindraceus", bundle: resourceBundle)

    /// The "photo-ferocactus-wislizeni" asset catalog image resource.
    static let photoFerocactusWislizeni = DeveloperToolsSupport.ImageResource(name: "photo-ferocactus-wislizeni", bundle: resourceBundle)

    /// The "photo-ficus-benghalensis" asset catalog image resource.
    static let photoFicusBenghalensis = DeveloperToolsSupport.ImageResource(name: "photo-ficus-benghalensis", bundle: resourceBundle)

    /// The "photo-ficus-benjamina" asset catalog image resource.
    static let photoFicusBenjamina = DeveloperToolsSupport.ImageResource(name: "photo-ficus-benjamina", bundle: resourceBundle)

    /// The "photo-ficus-carica" asset catalog image resource.
    static let photoFicusCarica = DeveloperToolsSupport.ImageResource(name: "photo-ficus-carica", bundle: resourceBundle)

    /// The "photo-ficus-elastica" asset catalog image resource.
    static let photoFicusElastica = DeveloperToolsSupport.ImageResource(name: "photo-ficus-elastica", bundle: resourceBundle)

    /// The "photo-ficus-lyrata" asset catalog image resource.
    static let photoFicusLyrata = DeveloperToolsSupport.ImageResource(name: "photo-ficus-lyrata", bundle: resourceBundle)

    /// The "photo-ficus-microcarpa" asset catalog image resource.
    static let photoFicusMicrocarpa = DeveloperToolsSupport.ImageResource(name: "photo-ficus-microcarpa", bundle: resourceBundle)

    /// The "photo-ficus-religiosa" asset catalog image resource.
    static let photoFicusReligiosa = DeveloperToolsSupport.ImageResource(name: "photo-ficus-religiosa", bundle: resourceBundle)

    /// The "photo-fittonia-albivenis" asset catalog image resource.
    static let photoFittoniaAlbivenis = DeveloperToolsSupport.ImageResource(name: "photo-fittonia-albivenis", bundle: resourceBundle)

    /// The "photo-fittonia-verschaffeltii" asset catalog image resource.
    static let photoFittoniaVerschaffeltii = DeveloperToolsSupport.ImageResource(name: "photo-fittonia-verschaffeltii", bundle: resourceBundle)

    /// The "photo-foeniculum-vulgare" asset catalog image resource.
    static let photoFoeniculumVulgare = DeveloperToolsSupport.ImageResource(name: "photo-foeniculum-vulgare", bundle: resourceBundle)

    /// The "photo-fragaria" asset catalog image resource.
    static let photoFragaria = DeveloperToolsSupport.ImageResource(name: "photo-fragaria", bundle: resourceBundle)

    /// The "photo-fragaria-ananassa" asset catalog image resource.
    static let photoFragariaAnanassa = DeveloperToolsSupport.ImageResource(name: "photo-fragaria-ananassa", bundle: resourceBundle)

    /// The "photo-fragaria-vesca" asset catalog image resource.
    static let photoFragariaVesca = DeveloperToolsSupport.ImageResource(name: "photo-fragaria-vesca", bundle: resourceBundle)

    /// The "photo-fuchsia" asset catalog image resource.
    static let photoFuchsia = DeveloperToolsSupport.ImageResource(name: "photo-fuchsia", bundle: resourceBundle)

    /// The "photo-fuchsia-excorticata" asset catalog image resource.
    static let photoFuchsiaExcorticata = DeveloperToolsSupport.ImageResource(name: "photo-fuchsia-excorticata", bundle: resourceBundle)

    /// The "photo-fuchsia-magellanica" asset catalog image resource.
    static let photoFuchsiaMagellanica = DeveloperToolsSupport.ImageResource(name: "photo-fuchsia-magellanica", bundle: resourceBundle)

    /// The "photo-fuchsia-triphylla" asset catalog image resource.
    static let photoFuchsiaTriphylla = DeveloperToolsSupport.ImageResource(name: "photo-fuchsia-triphylla", bundle: resourceBundle)

    /// The "photo-gaillardia-pulchella" asset catalog image resource.
    static let photoGaillardiaPulchella = DeveloperToolsSupport.ImageResource(name: "photo-gaillardia-pulchella", bundle: resourceBundle)

    /// The "photo-gardenia-jasminoides" asset catalog image resource.
    static let photoGardeniaJasminoides = DeveloperToolsSupport.ImageResource(name: "photo-gardenia-jasminoides", bundle: resourceBundle)

    /// The "photo-gerbera-jamesonii" asset catalog image resource.
    static let photoGerberaJamesonii = DeveloperToolsSupport.ImageResource(name: "photo-gerbera-jamesonii", bundle: resourceBundle)

    /// The "photo-gladiolus-communis" asset catalog image resource.
    static let photoGladiolusCommunis = DeveloperToolsSupport.ImageResource(name: "photo-gladiolus-communis", bundle: resourceBundle)

    /// The "photo-gladiolus-dalenii" asset catalog image resource.
    static let photoGladiolusDalenii = DeveloperToolsSupport.ImageResource(name: "photo-gladiolus-dalenii", bundle: resourceBundle)

    /// The "photo-gladiolus-hybridus" asset catalog image resource.
    static let photoGladiolusHybridus = DeveloperToolsSupport.ImageResource(name: "photo-gladiolus-hybridus", bundle: resourceBundle)

    /// The "photo-gladiolus-italicus" asset catalog image resource.
    static let photoGladiolusItalicus = DeveloperToolsSupport.ImageResource(name: "photo-gladiolus-italicus", bundle: resourceBundle)

    /// The "photo-glebionis-coronaria" asset catalog image resource.
    static let photoGlebionisCoronaria = DeveloperToolsSupport.ImageResource(name: "photo-glebionis-coronaria", bundle: resourceBundle)

    /// The "photo-goeppertia-insignis" asset catalog image resource.
    static let photoGoeppertiaInsignis = DeveloperToolsSupport.ImageResource(name: "photo-goeppertia-insignis", bundle: resourceBundle)

    /// The "photo-goeppertia-makoyana" asset catalog image resource.
    static let photoGoeppertiaMakoyana = DeveloperToolsSupport.ImageResource(name: "photo-goeppertia-makoyana", bundle: resourceBundle)

    /// The "photo-goeppertia-orbifolia" asset catalog image resource.
    static let photoGoeppertiaOrbifolia = DeveloperToolsSupport.ImageResource(name: "photo-goeppertia-orbifolia", bundle: resourceBundle)

    /// The "photo-goeppertia-warszewiczii" asset catalog image resource.
    static let photoGoeppertiaWarszewiczii = DeveloperToolsSupport.ImageResource(name: "photo-goeppertia-warszewiczii", bundle: resourceBundle)

    /// The "photo-gomphrena" asset catalog image resource.
    static let photoGomphrena = DeveloperToolsSupport.ImageResource(name: "photo-gomphrena", bundle: resourceBundle)

    /// The "photo-guzmania-lingulata" asset catalog image resource.
    static let photoGuzmaniaLingulata = DeveloperToolsSupport.ImageResource(name: "photo-guzmania-lingulata", bundle: resourceBundle)

    /// The "photo-haworthia-attenuata" asset catalog image resource.
    static let photoHaworthiaAttenuata = DeveloperToolsSupport.ImageResource(name: "photo-haworthia-attenuata", bundle: resourceBundle)

    /// The "photo-haworthia-cooperi" asset catalog image resource.
    static let photoHaworthiaCooperi = DeveloperToolsSupport.ImageResource(name: "photo-haworthia-cooperi", bundle: resourceBundle)

    /// The "photo-haworthia-fasciata" asset catalog image resource.
    static let photoHaworthiaFasciata = DeveloperToolsSupport.ImageResource(name: "photo-haworthia-fasciata", bundle: resourceBundle)

    /// The "photo-haworthia-limifolia" asset catalog image resource.
    static let photoHaworthiaLimifolia = DeveloperToolsSupport.ImageResource(name: "photo-haworthia-limifolia", bundle: resourceBundle)

    /// The "photo-haworthia-retusa" asset catalog image resource.
    static let photoHaworthiaRetusa = DeveloperToolsSupport.ImageResource(name: "photo-haworthia-retusa", bundle: resourceBundle)

    /// The "photo-haworthiopsis-attenuata" asset catalog image resource.
    static let photoHaworthiopsisAttenuata = DeveloperToolsSupport.ImageResource(name: "photo-haworthiopsis-attenuata", bundle: resourceBundle)

    /// The "photo-hedera-helix" asset catalog image resource.
    static let photoHederaHelix = DeveloperToolsSupport.ImageResource(name: "photo-hedera-helix", bundle: resourceBundle)

    /// The "photo-helianthus-annuus" asset catalog image resource.
    static let photoHelianthusAnnuus = DeveloperToolsSupport.ImageResource(name: "photo-helianthus-annuus", bundle: resourceBundle)

    /// The "photo-heliconia-bihai" asset catalog image resource.
    static let photoHeliconiaBihai = DeveloperToolsSupport.ImageResource(name: "photo-heliconia-bihai", bundle: resourceBundle)

    /// The "photo-heliconia-psittacorum" asset catalog image resource.
    static let photoHeliconiaPsittacorum = DeveloperToolsSupport.ImageResource(name: "photo-heliconia-psittacorum", bundle: resourceBundle)

    /// The "photo-heliconia-rostrata" asset catalog image resource.
    static let photoHeliconiaRostrata = DeveloperToolsSupport.ImageResource(name: "photo-heliconia-rostrata", bundle: resourceBundle)

    /// The "photo-hibiscus-mutabilis" asset catalog image resource.
    static let photoHibiscusMutabilis = DeveloperToolsSupport.ImageResource(name: "photo-hibiscus-mutabilis", bundle: resourceBundle)

    /// The "photo-hibiscus-rosa-sinensis" asset catalog image resource.
    static let photoHibiscusRosaSinensis = DeveloperToolsSupport.ImageResource(name: "photo-hibiscus-rosa-sinensis", bundle: resourceBundle)

    /// The "photo-hibiscus-sabdariffa" asset catalog image resource.
    static let photoHibiscusSabdariffa = DeveloperToolsSupport.ImageResource(name: "photo-hibiscus-sabdariffa", bundle: resourceBundle)

    /// The "photo-hibiscus-syriacus" asset catalog image resource.
    static let photoHibiscusSyriacus = DeveloperToolsSupport.ImageResource(name: "photo-hibiscus-syriacus", bundle: resourceBundle)

    /// The "photo-homalomena" asset catalog image resource.
    static let photoHomalomena = DeveloperToolsSupport.ImageResource(name: "photo-homalomena", bundle: resourceBundle)

    /// The "photo-hosta-plantaginea" asset catalog image resource.
    static let photoHostaPlantaginea = DeveloperToolsSupport.ImageResource(name: "photo-hosta-plantaginea", bundle: resourceBundle)

    /// The "photo-hosta-sieboldiana" asset catalog image resource.
    static let photoHostaSieboldiana = DeveloperToolsSupport.ImageResource(name: "photo-hosta-sieboldiana", bundle: resourceBundle)

    /// The "photo-hosta-ventricosa" asset catalog image resource.
    static let photoHostaVentricosa = DeveloperToolsSupport.ImageResource(name: "photo-hosta-ventricosa", bundle: resourceBundle)

    /// The "photo-howea-forsteriana" asset catalog image resource.
    static let photoHoweaForsteriana = DeveloperToolsSupport.ImageResource(name: "photo-howea-forsteriana", bundle: resourceBundle)

    /// The "photo-hoya-australis" asset catalog image resource.
    static let photoHoyaAustralis = DeveloperToolsSupport.ImageResource(name: "photo-hoya-australis", bundle: resourceBundle)

    /// The "photo-hoya-carnosa" asset catalog image resource.
    static let photoHoyaCarnosa = DeveloperToolsSupport.ImageResource(name: "photo-hoya-carnosa", bundle: resourceBundle)

    /// The "photo-hoya-kerrii" asset catalog image resource.
    static let photoHoyaKerrii = DeveloperToolsSupport.ImageResource(name: "photo-hoya-kerrii", bundle: resourceBundle)

    /// The "photo-hoya-pubicalyx" asset catalog image resource.
    static let photoHoyaPubicalyx = DeveloperToolsSupport.ImageResource(name: "photo-hoya-pubicalyx", bundle: resourceBundle)

    /// The "photo-hydrangea" asset catalog image resource.
    static let photoHydrangea = DeveloperToolsSupport.ImageResource(name: "photo-hydrangea", bundle: resourceBundle)

    /// The "photo-hydrangea-arborescens" asset catalog image resource.
    static let photoHydrangeaArborescens = DeveloperToolsSupport.ImageResource(name: "photo-hydrangea-arborescens", bundle: resourceBundle)

    /// The "photo-hydrangea-macrophylla" asset catalog image resource.
    static let photoHydrangeaMacrophylla = DeveloperToolsSupport.ImageResource(name: "photo-hydrangea-macrophylla", bundle: resourceBundle)

    /// The "photo-hydrangea-paniculata" asset catalog image resource.
    static let photoHydrangeaPaniculata = DeveloperToolsSupport.ImageResource(name: "photo-hydrangea-paniculata", bundle: resourceBundle)

    /// The "photo-hydrangea-quercifolia" asset catalog image resource.
    static let photoHydrangeaQuercifolia = DeveloperToolsSupport.ImageResource(name: "photo-hydrangea-quercifolia", bundle: resourceBundle)

    /// The "photo-hylotelephium-spectabile" asset catalog image resource.
    static let photoHylotelephiumSpectabile = DeveloperToolsSupport.ImageResource(name: "photo-hylotelephium-spectabile", bundle: resourceBundle)

    /// The "photo-hypoestes-phyllostachya" asset catalog image resource.
    static let photoHypoestesPhyllostachya = DeveloperToolsSupport.ImageResource(name: "photo-hypoestes-phyllostachya", bundle: resourceBundle)

    /// The "photo-impatiens-balsamina" asset catalog image resource.
    static let photoImpatiensBalsamina = DeveloperToolsSupport.ImageResource(name: "photo-impatiens-balsamina", bundle: resourceBundle)

    /// The "photo-impatiens-hawkeri" asset catalog image resource.
    static let photoImpatiensHawkeri = DeveloperToolsSupport.ImageResource(name: "photo-impatiens-hawkeri", bundle: resourceBundle)

    /// The "photo-impatiens-walleriana" asset catalog image resource.
    static let photoImpatiensWalleriana = DeveloperToolsSupport.ImageResource(name: "photo-impatiens-walleriana", bundle: resourceBundle)

    /// The "photo-ipomoea-batatas" asset catalog image resource.
    static let photoIpomoeaBatatas = DeveloperToolsSupport.ImageResource(name: "photo-ipomoea-batatas", bundle: resourceBundle)

    /// The "photo-ipomoea-indica" asset catalog image resource.
    static let photoIpomoeaIndica = DeveloperToolsSupport.ImageResource(name: "photo-ipomoea-indica", bundle: resourceBundle)

    /// The "photo-ipomoea-nil" asset catalog image resource.
    static let photoIpomoeaNil = DeveloperToolsSupport.ImageResource(name: "photo-ipomoea-nil", bundle: resourceBundle)

    /// The "photo-ipomoea-purpurea" asset catalog image resource.
    static let photoIpomoeaPurpurea = DeveloperToolsSupport.ImageResource(name: "photo-ipomoea-purpurea", bundle: resourceBundle)

    /// The "photo-ipomoea-tricolor" asset catalog image resource.
    static let photoIpomoeaTricolor = DeveloperToolsSupport.ImageResource(name: "photo-ipomoea-tricolor", bundle: resourceBundle)

    /// The "photo-iris-ensata" asset catalog image resource.
    static let photoIrisEnsata = DeveloperToolsSupport.ImageResource(name: "photo-iris-ensata", bundle: resourceBundle)

    /// The "photo-iris-germanica" asset catalog image resource.
    static let photoIrisGermanica = DeveloperToolsSupport.ImageResource(name: "photo-iris-germanica", bundle: resourceBundle)

    /// The "photo-iris-pseudacorus" asset catalog image resource.
    static let photoIrisPseudacorus = DeveloperToolsSupport.ImageResource(name: "photo-iris-pseudacorus", bundle: resourceBundle)

    /// The "photo-iris-reticulata" asset catalog image resource.
    static let photoIrisReticulata = DeveloperToolsSupport.ImageResource(name: "photo-iris-reticulata", bundle: resourceBundle)

    /// The "photo-iris-sibirica" asset catalog image resource.
    static let photoIrisSibirica = DeveloperToolsSupport.ImageResource(name: "photo-iris-sibirica", bundle: resourceBundle)

    /// The "photo-ixora-coccinea" asset catalog image resource.
    static let photoIxoraCoccinea = DeveloperToolsSupport.ImageResource(name: "photo-ixora-coccinea", bundle: resourceBundle)

    /// The "photo-jacaranda-mimosifolia" asset catalog image resource.
    static let photoJacarandaMimosifolia = DeveloperToolsSupport.ImageResource(name: "photo-jacaranda-mimosifolia", bundle: resourceBundle)

    /// The "photo-jasminum-grandiflorum" asset catalog image resource.
    static let photoJasminumGrandiflorum = DeveloperToolsSupport.ImageResource(name: "photo-jasminum-grandiflorum", bundle: resourceBundle)

    /// The "photo-jasminum-multiflorum" asset catalog image resource.
    static let photoJasminumMultiflorum = DeveloperToolsSupport.ImageResource(name: "photo-jasminum-multiflorum", bundle: resourceBundle)

    /// The "photo-jasminum-officinale" asset catalog image resource.
    static let photoJasminumOfficinale = DeveloperToolsSupport.ImageResource(name: "photo-jasminum-officinale", bundle: resourceBundle)

    /// The "photo-jasminum-polyanthum" asset catalog image resource.
    static let photoJasminumPolyanthum = DeveloperToolsSupport.ImageResource(name: "photo-jasminum-polyanthum", bundle: resourceBundle)

    /// The "photo-jasminum-sambac" asset catalog image resource.
    static let photoJasminumSambac = DeveloperToolsSupport.ImageResource(name: "photo-jasminum-sambac", bundle: resourceBundle)

    /// The "photo-juniperus-chinensis" asset catalog image resource.
    static let photoJuniperusChinensis = DeveloperToolsSupport.ImageResource(name: "photo-juniperus-chinensis", bundle: resourceBundle)

    /// The "photo-juniperus-procumbens" asset catalog image resource.
    static let photoJuniperusProcumbens = DeveloperToolsSupport.ImageResource(name: "photo-juniperus-procumbens", bundle: resourceBundle)

    /// The "photo-kalanchoe" asset catalog image resource.
    static let photoKalanchoe = DeveloperToolsSupport.ImageResource(name: "photo-kalanchoe", bundle: resourceBundle)

    /// The "photo-lactuca-sativa" asset catalog image resource.
    static let photoLactucaSativa = DeveloperToolsSupport.ImageResource(name: "photo-lactuca-sativa", bundle: resourceBundle)

    /// The "photo-lagenaria-siceraria" asset catalog image resource.
    static let photoLagenariaSiceraria = DeveloperToolsSupport.ImageResource(name: "photo-lagenaria-siceraria", bundle: resourceBundle)

    /// The "photo-lagerstroemia-indica" asset catalog image resource.
    static let photoLagerstroemiaIndica = DeveloperToolsSupport.ImageResource(name: "photo-lagerstroemia-indica", bundle: resourceBundle)

    /// The "photo-lagerstroemia-speciosa" asset catalog image resource.
    static let photoLagerstroemiaSpeciosa = DeveloperToolsSupport.ImageResource(name: "photo-lagerstroemia-speciosa", bundle: resourceBundle)

    /// The "photo-lantana-camara" asset catalog image resource.
    static let photoLantanaCamara = DeveloperToolsSupport.ImageResource(name: "photo-lantana-camara", bundle: resourceBundle)

    /// The "photo-lathyrus-odoratus" asset catalog image resource.
    static let photoLathyrusOdoratus = DeveloperToolsSupport.ImageResource(name: "photo-lathyrus-odoratus", bundle: resourceBundle)

    /// The "photo-laurus-nobilis" asset catalog image resource.
    static let photoLaurusNobilis = DeveloperToolsSupport.ImageResource(name: "photo-laurus-nobilis", bundle: resourceBundle)

    /// The "photo-lavandula-angustifolia" asset catalog image resource.
    static let photoLavandulaAngustifolia = DeveloperToolsSupport.ImageResource(name: "photo-lavandula-angustifolia", bundle: resourceBundle)

    /// The "photo-lavandula-dentata" asset catalog image resource.
    static let photoLavandulaDentata = DeveloperToolsSupport.ImageResource(name: "photo-lavandula-dentata", bundle: resourceBundle)

    /// The "photo-lavandula-latifolia" asset catalog image resource.
    static let photoLavandulaLatifolia = DeveloperToolsSupport.ImageResource(name: "photo-lavandula-latifolia", bundle: resourceBundle)

    /// The "photo-lavandula-stoechas" asset catalog image resource.
    static let photoLavandulaStoechas = DeveloperToolsSupport.ImageResource(name: "photo-lavandula-stoechas", bundle: resourceBundle)

    /// The "photo-lawsonia-inermis" asset catalog image resource.
    static let photoLawsoniaInermis = DeveloperToolsSupport.ImageResource(name: "photo-lawsonia-inermis", bundle: resourceBundle)

    /// The "photo-lemon-verbena" asset catalog image resource.
    static let photoLemonVerbena = DeveloperToolsSupport.ImageResource(name: "photo-lemon-verbena", bundle: resourceBundle)

    /// The "photo-lettuce" asset catalog image resource.
    static let photoLettuce = DeveloperToolsSupport.ImageResource(name: "photo-lettuce", bundle: resourceBundle)

    /// The "photo-ligustrum-lucidum" asset catalog image resource.
    static let photoLigustrumLucidum = DeveloperToolsSupport.ImageResource(name: "photo-ligustrum-lucidum", bundle: resourceBundle)

    /// The "photo-ligustrum-ovalifolium" asset catalog image resource.
    static let photoLigustrumOvalifolium = DeveloperToolsSupport.ImageResource(name: "photo-ligustrum-ovalifolium", bundle: resourceBundle)

    /// The "photo-ligustrum-vulgare" asset catalog image resource.
    static let photoLigustrumVulgare = DeveloperToolsSupport.ImageResource(name: "photo-ligustrum-vulgare", bundle: resourceBundle)

    /// The "photo-lilium-bulbiferum" asset catalog image resource.
    static let photoLiliumBulbiferum = DeveloperToolsSupport.ImageResource(name: "photo-lilium-bulbiferum", bundle: resourceBundle)

    /// The "photo-lilium-candidum" asset catalog image resource.
    static let photoLiliumCandidum = DeveloperToolsSupport.ImageResource(name: "photo-lilium-candidum", bundle: resourceBundle)

    /// The "photo-lilium-hybrid" asset catalog image resource.
    static let photoLiliumHybrid = DeveloperToolsSupport.ImageResource(name: "photo-lilium-hybrid", bundle: resourceBundle)

    /// The "photo-lilium-lancifolium" asset catalog image resource.
    static let photoLiliumLancifolium = DeveloperToolsSupport.ImageResource(name: "photo-lilium-lancifolium", bundle: resourceBundle)

    /// The "photo-lilium-longiflorum" asset catalog image resource.
    static let photoLiliumLongiflorum = DeveloperToolsSupport.ImageResource(name: "photo-lilium-longiflorum", bundle: resourceBundle)

    /// The "photo-lilium-regale" asset catalog image resource.
    static let photoLiliumRegale = DeveloperToolsSupport.ImageResource(name: "photo-lilium-regale", bundle: resourceBundle)

    /// The "photo-lily" asset catalog image resource.
    static let photoLily = DeveloperToolsSupport.ImageResource(name: "photo-lily", bundle: resourceBundle)

    /// The "photo-lipstick-plant" asset catalog image resource.
    static let photoLipstickPlant = DeveloperToolsSupport.ImageResource(name: "photo-lipstick-plant", bundle: resourceBundle)

    /// The "photo-litchi-chinensis" asset catalog image resource.
    static let photoLitchiChinensis = DeveloperToolsSupport.ImageResource(name: "photo-litchi-chinensis", bundle: resourceBundle)

    /// The "photo-lithops-aucampiae" asset catalog image resource.
    static let photoLithopsAucampiae = DeveloperToolsSupport.ImageResource(name: "photo-lithops-aucampiae", bundle: resourceBundle)

    /// The "photo-luffa-acutangula" asset catalog image resource.
    static let photoLuffaAcutangula = DeveloperToolsSupport.ImageResource(name: "photo-luffa-acutangula", bundle: resourceBundle)

    /// The "photo-luffa-aegyptiaca" asset catalog image resource.
    static let photoLuffaAegyptiaca = DeveloperToolsSupport.ImageResource(name: "photo-luffa-aegyptiaca", bundle: resourceBundle)

    /// The "photo-lupinus-polyphyllus" asset catalog image resource.
    static let photoLupinusPolyphyllus = DeveloperToolsSupport.ImageResource(name: "photo-lupinus-polyphyllus", bundle: resourceBundle)

    /// The "photo-magnolia-grandiflora" asset catalog image resource.
    static let photoMagnoliaGrandiflora = DeveloperToolsSupport.ImageResource(name: "photo-magnolia-grandiflora", bundle: resourceBundle)

    /// The "photo-magnolia-liliiflora" asset catalog image resource.
    static let photoMagnoliaLiliiflora = DeveloperToolsSupport.ImageResource(name: "photo-magnolia-liliiflora", bundle: resourceBundle)

    /// The "photo-magnolia-soulangeana" asset catalog image resource.
    static let photoMagnoliaSoulangeana = DeveloperToolsSupport.ImageResource(name: "photo-magnolia-soulangeana", bundle: resourceBundle)

    /// The "photo-magnolia-stellata" asset catalog image resource.
    static let photoMagnoliaStellata = DeveloperToolsSupport.ImageResource(name: "photo-magnolia-stellata", bundle: resourceBundle)

    /// The "photo-majesty-palm" asset catalog image resource.
    static let photoMajestyPalm = DeveloperToolsSupport.ImageResource(name: "photo-majesty-palm", bundle: resourceBundle)

    /// The "photo-malus-domestica" asset catalog image resource.
    static let photoMalusDomestica = DeveloperToolsSupport.ImageResource(name: "photo-malus-domestica", bundle: resourceBundle)

    /// The "photo-mangifera-indica" asset catalog image resource.
    static let photoMangiferaIndica = DeveloperToolsSupport.ImageResource(name: "photo-mangifera-indica", bundle: resourceBundle)

    /// The "photo-manilkara-zapota" asset catalog image resource.
    static let photoManilkaraZapota = DeveloperToolsSupport.ImageResource(name: "photo-manilkara-zapota", bundle: resourceBundle)

    /// The "photo-maranta-arundinacea" asset catalog image resource.
    static let photoMarantaArundinacea = DeveloperToolsSupport.ImageResource(name: "photo-maranta-arundinacea", bundle: resourceBundle)

    /// The "photo-maranta-leuconeura" asset catalog image resource.
    static let photoMarantaLeuconeura = DeveloperToolsSupport.ImageResource(name: "photo-maranta-leuconeura", bundle: resourceBundle)

    /// The "photo-marjoram" asset catalog image resource.
    static let photoMarjoram = DeveloperToolsSupport.ImageResource(name: "photo-marjoram", bundle: resourceBundle)

    /// The "photo-matricaria-chamomilla" asset catalog image resource.
    static let photoMatricariaChamomilla = DeveloperToolsSupport.ImageResource(name: "photo-matricaria-chamomilla", bundle: resourceBundle)

    /// The "photo-melissa-officinalis" asset catalog image resource.
    static let photoMelissaOfficinalis = DeveloperToolsSupport.ImageResource(name: "photo-melissa-officinalis", bundle: resourceBundle)

    /// The "photo-mentha" asset catalog image resource.
    static let photoMentha = DeveloperToolsSupport.ImageResource(name: "photo-mentha", bundle: resourceBundle)

    /// The "photo-mentha-arvensis" asset catalog image resource.
    static let photoMenthaArvensis = DeveloperToolsSupport.ImageResource(name: "photo-mentha-arvensis", bundle: resourceBundle)

    /// The "photo-mentha-piperita" asset catalog image resource.
    static let photoMenthaPiperita = DeveloperToolsSupport.ImageResource(name: "photo-mentha-piperita", bundle: resourceBundle)

    /// The "photo-mentha-pulegium" asset catalog image resource.
    static let photoMenthaPulegium = DeveloperToolsSupport.ImageResource(name: "photo-mentha-pulegium", bundle: resourceBundle)

    /// The "photo-mentha-spicata" asset catalog image resource.
    static let photoMenthaSpicata = DeveloperToolsSupport.ImageResource(name: "photo-mentha-spicata", bundle: resourceBundle)

    /// The "photo-meyer-lemon" asset catalog image resource.
    static let photoMeyerLemon = DeveloperToolsSupport.ImageResource(name: "photo-meyer-lemon", bundle: resourceBundle)

    /// The "photo-mimosa-pudica" asset catalog image resource.
    static let photoMimosaPudica = DeveloperToolsSupport.ImageResource(name: "photo-mimosa-pudica", bundle: resourceBundle)

    /// The "photo-momordica-charantia" asset catalog image resource.
    static let photoMomordicaCharantia = DeveloperToolsSupport.ImageResource(name: "photo-momordica-charantia", bundle: resourceBundle)

    /// The "photo-monstera-adansonii" asset catalog image resource.
    static let photoMonsteraAdansonii = DeveloperToolsSupport.ImageResource(name: "photo-monstera-adansonii", bundle: resourceBundle)

    /// The "photo-monstera-deliciosa" asset catalog image resource.
    static let photoMonsteraDeliciosa = DeveloperToolsSupport.ImageResource(name: "photo-monstera-deliciosa", bundle: resourceBundle)

    /// The "photo-monstera-dubia" asset catalog image resource.
    static let photoMonsteraDubia = DeveloperToolsSupport.ImageResource(name: "photo-monstera-dubia", bundle: resourceBundle)

    /// The "photo-monstera-obliqua" asset catalog image resource.
    static let photoMonsteraObliqua = DeveloperToolsSupport.ImageResource(name: "photo-monstera-obliqua", bundle: resourceBundle)

    /// The "photo-moringa-oleifera" asset catalog image resource.
    static let photoMoringaOleifera = DeveloperToolsSupport.ImageResource(name: "photo-moringa-oleifera", bundle: resourceBundle)

    /// The "photo-morus-alba" asset catalog image resource.
    static let photoMorusAlba = DeveloperToolsSupport.ImageResource(name: "photo-morus-alba", bundle: resourceBundle)

    /// The "photo-morus-nigra" asset catalog image resource.
    static let photoMorusNigra = DeveloperToolsSupport.ImageResource(name: "photo-morus-nigra", bundle: resourceBundle)

    /// The "photo-morus-rubra" asset catalog image resource.
    static let photoMorusRubra = DeveloperToolsSupport.ImageResource(name: "photo-morus-rubra", bundle: resourceBundle)

    /// The "photo-murraya-koenigii" asset catalog image resource.
    static let photoMurrayaKoenigii = DeveloperToolsSupport.ImageResource(name: "photo-murraya-koenigii", bundle: resourceBundle)

    /// The "photo-musa-acuminata" asset catalog image resource.
    static let photoMusaAcuminata = DeveloperToolsSupport.ImageResource(name: "photo-musa-acuminata", bundle: resourceBundle)

    /// The "photo-musa-balbisiana" asset catalog image resource.
    static let photoMusaBalbisiana = DeveloperToolsSupport.ImageResource(name: "photo-musa-balbisiana", bundle: resourceBundle)

    /// The "photo-musa-paradisiaca" asset catalog image resource.
    static let photoMusaParadisiaca = DeveloperToolsSupport.ImageResource(name: "photo-musa-paradisiaca", bundle: resourceBundle)

    /// The "photo-narcissus-poeticus" asset catalog image resource.
    static let photoNarcissusPoeticus = DeveloperToolsSupport.ImageResource(name: "photo-narcissus-poeticus", bundle: resourceBundle)

    /// The "photo-narcissus-pseudonarcissus" asset catalog image resource.
    static let photoNarcissusPseudonarcissus = DeveloperToolsSupport.ImageResource(name: "photo-narcissus-pseudonarcissus", bundle: resourceBundle)

    /// The "photo-narcissus-tazetta" asset catalog image resource.
    static let photoNarcissusTazetta = DeveloperToolsSupport.ImageResource(name: "photo-narcissus-tazetta", bundle: resourceBundle)

    /// The "photo-nelumbo-nucifera" asset catalog image resource.
    static let photoNelumboNucifera = DeveloperToolsSupport.ImageResource(name: "photo-nelumbo-nucifera", bundle: resourceBundle)

    /// The "photo-neoregelia-carolinae" asset catalog image resource.
    static let photoNeoregeliaCarolinae = DeveloperToolsSupport.ImageResource(name: "photo-neoregelia-carolinae", bundle: resourceBundle)

    /// The "photo-nepenthes-alata" asset catalog image resource.
    static let photoNepenthesAlata = DeveloperToolsSupport.ImageResource(name: "photo-nepenthes-alata", bundle: resourceBundle)

    /// The "photo-nepenthes-rajah" asset catalog image resource.
    static let photoNepenthesRajah = DeveloperToolsSupport.ImageResource(name: "photo-nepenthes-rajah", bundle: resourceBundle)

    /// The "photo-nepeta-cataria" asset catalog image resource.
    static let photoNepetaCataria = DeveloperToolsSupport.ImageResource(name: "photo-nepeta-cataria", bundle: resourceBundle)

    /// The "photo-nephrolepis-exaltata" asset catalog image resource.
    static let photoNephrolepisExaltata = DeveloperToolsSupport.ImageResource(name: "photo-nephrolepis-exaltata", bundle: resourceBundle)

    /// The "photo-nerium-oleander" asset catalog image resource.
    static let photoNeriumOleander = DeveloperToolsSupport.ImageResource(name: "photo-nerium-oleander", bundle: resourceBundle)

    /// The "photo-nerve-plant" asset catalog image resource.
    static let photoNervePlant = DeveloperToolsSupport.ImageResource(name: "photo-nerve-plant", bundle: resourceBundle)

    /// The "photo-nyctanthes-arbor-tristis" asset catalog image resource.
    static let photoNyctanthesArborTristis = DeveloperToolsSupport.ImageResource(name: "photo-nyctanthes-arbor-tristis", bundle: resourceBundle)

    /// The "photo-nymphaea-alba" asset catalog image resource.
    static let photoNymphaeaAlba = DeveloperToolsSupport.ImageResource(name: "photo-nymphaea-alba", bundle: resourceBundle)

    /// The "photo-nymphaea-caerulea" asset catalog image resource.
    static let photoNymphaeaCaerulea = DeveloperToolsSupport.ImageResource(name: "photo-nymphaea-caerulea", bundle: resourceBundle)

    /// The "photo-nymphaea-nouchali" asset catalog image resource.
    static let photoNymphaeaNouchali = DeveloperToolsSupport.ImageResource(name: "photo-nymphaea-nouchali", bundle: resourceBundle)

    /// The "photo-ocimum-americanum" asset catalog image resource.
    static let photoOcimumAmericanum = DeveloperToolsSupport.ImageResource(name: "photo-ocimum-americanum", bundle: resourceBundle)

    /// The "photo-ocimum-basilicum" asset catalog image resource.
    static let photoOcimumBasilicum = DeveloperToolsSupport.ImageResource(name: "photo-ocimum-basilicum", bundle: resourceBundle)

    /// The "photo-ocimum-gratissimum" asset catalog image resource.
    static let photoOcimumGratissimum = DeveloperToolsSupport.ImageResource(name: "photo-ocimum-gratissimum", bundle: resourceBundle)

    /// The "photo-ocimum-sanctum" asset catalog image resource.
    static let photoOcimumSanctum = DeveloperToolsSupport.ImageResource(name: "photo-ocimum-sanctum", bundle: resourceBundle)

    /// The "photo-ocimum-tenuiflorum" asset catalog image resource.
    static let photoOcimumTenuiflorum = DeveloperToolsSupport.ImageResource(name: "photo-ocimum-tenuiflorum", bundle: resourceBundle)

    /// The "photo-olea-europaea" asset catalog image resource.
    static let photoOleaEuropaea = DeveloperToolsSupport.ImageResource(name: "photo-olea-europaea", bundle: resourceBundle)

    /// The "photo-onion" asset catalog image resource.
    static let photoOnion = DeveloperToolsSupport.ImageResource(name: "photo-onion", bundle: resourceBundle)

    /// The "photo-opuntia-ficus-indica" asset catalog image resource.
    static let photoOpuntiaFicusIndica = DeveloperToolsSupport.ImageResource(name: "photo-opuntia-ficus-indica", bundle: resourceBundle)

    /// The "photo-opuntia-microdasys" asset catalog image resource.
    static let photoOpuntiaMicrodasys = DeveloperToolsSupport.ImageResource(name: "photo-opuntia-microdasys", bundle: resourceBundle)

    /// The "photo-orchid" asset catalog image resource.
    static let photoOrchid = DeveloperToolsSupport.ImageResource(name: "photo-orchid", bundle: resourceBundle)

    /// The "photo-origanum-majorana" asset catalog image resource.
    static let photoOriganumMajorana = DeveloperToolsSupport.ImageResource(name: "photo-origanum-majorana", bundle: resourceBundle)

    /// The "photo-origanum-vulgare" asset catalog image resource.
    static let photoOriganumVulgare = DeveloperToolsSupport.ImageResource(name: "photo-origanum-vulgare", bundle: resourceBundle)

    /// The "photo-ornamental-grass" asset catalog image resource.
    static let photoOrnamentalGrass = DeveloperToolsSupport.ImageResource(name: "photo-ornamental-grass", bundle: resourceBundle)

    /// The "photo-osteospermum-ecklonis" asset catalog image resource.
    static let photoOsteospermumEcklonis = DeveloperToolsSupport.ImageResource(name: "photo-osteospermum-ecklonis", bundle: resourceBundle)

    /// The "photo-oxalis-triangularis" asset catalog image resource.
    static let photoOxalisTriangularis = DeveloperToolsSupport.ImageResource(name: "photo-oxalis-triangularis", bundle: resourceBundle)

    /// The "photo-paeonia-lactiflora" asset catalog image resource.
    static let photoPaeoniaLactiflora = DeveloperToolsSupport.ImageResource(name: "photo-paeonia-lactiflora", bundle: resourceBundle)

    /// The "photo-paeonia-officinalis" asset catalog image resource.
    static let photoPaeoniaOfficinalis = DeveloperToolsSupport.ImageResource(name: "photo-paeonia-officinalis", bundle: resourceBundle)

    /// The "photo-paeonia-suffruticosa" asset catalog image resource.
    static let photoPaeoniaSuffruticosa = DeveloperToolsSupport.ImageResource(name: "photo-paeonia-suffruticosa", bundle: resourceBundle)

    /// The "photo-pandanus-amaryllifolius" asset catalog image resource.
    static let photoPandanusAmaryllifolius = DeveloperToolsSupport.ImageResource(name: "photo-pandanus-amaryllifolius", bundle: resourceBundle)

    /// The "photo-passiflora-edulis" asset catalog image resource.
    static let photoPassifloraEdulis = DeveloperToolsSupport.ImageResource(name: "photo-passiflora-edulis", bundle: resourceBundle)

    /// The "photo-passion-flower" asset catalog image resource.
    static let photoPassionFlower = DeveloperToolsSupport.ImageResource(name: "photo-passion-flower", bundle: resourceBundle)

    /// The "photo-pelargonium" asset catalog image resource.
    static let photoPelargonium = DeveloperToolsSupport.ImageResource(name: "photo-pelargonium", bundle: resourceBundle)

    /// The "photo-pelargonium-grandiflorum" asset catalog image resource.
    static let photoPelargoniumGrandiflorum = DeveloperToolsSupport.ImageResource(name: "photo-pelargonium-grandiflorum", bundle: resourceBundle)

    /// The "photo-pelargonium-graveolens" asset catalog image resource.
    static let photoPelargoniumGraveolens = DeveloperToolsSupport.ImageResource(name: "photo-pelargonium-graveolens", bundle: resourceBundle)

    /// The "photo-pelargonium-peltatum" asset catalog image resource.
    static let photoPelargoniumPeltatum = DeveloperToolsSupport.ImageResource(name: "photo-pelargonium-peltatum", bundle: resourceBundle)

    /// The "photo-pelargonium-zonale" asset catalog image resource.
    static let photoPelargoniumZonale = DeveloperToolsSupport.ImageResource(name: "photo-pelargonium-zonale", bundle: resourceBundle)

    /// The "photo-pellaea-rotundifolia" asset catalog image resource.
    static let photoPellaeaRotundifolia = DeveloperToolsSupport.ImageResource(name: "photo-pellaea-rotundifolia", bundle: resourceBundle)

    /// The "photo-pentas-lanceolata" asset catalog image resource.
    static let photoPentasLanceolata = DeveloperToolsSupport.ImageResource(name: "photo-pentas-lanceolata", bundle: resourceBundle)

    /// The "photo-peperomia-argyreia" asset catalog image resource.
    static let photoPeperomiaArgyreia = DeveloperToolsSupport.ImageResource(name: "photo-peperomia-argyreia", bundle: resourceBundle)

    /// The "photo-peperomia-caperata" asset catalog image resource.
    static let photoPeperomiaCaperata = DeveloperToolsSupport.ImageResource(name: "photo-peperomia-caperata", bundle: resourceBundle)

    /// The "photo-peperomia-obtusifolia" asset catalog image resource.
    static let photoPeperomiaObtusifolia = DeveloperToolsSupport.ImageResource(name: "photo-peperomia-obtusifolia", bundle: resourceBundle)

    /// The "photo-persea-americana" asset catalog image resource.
    static let photoPerseaAmericana = DeveloperToolsSupport.ImageResource(name: "photo-persea-americana", bundle: resourceBundle)

    /// The "photo-petroselinum-crispum" asset catalog image resource.
    static let photoPetroselinumCrispum = DeveloperToolsSupport.ImageResource(name: "photo-petroselinum-crispum", bundle: resourceBundle)

    /// The "photo-petunia" asset catalog image resource.
    static let photoPetunia = DeveloperToolsSupport.ImageResource(name: "photo-petunia", bundle: resourceBundle)

    /// The "photo-petunia-axillaris" asset catalog image resource.
    static let photoPetuniaAxillaris = DeveloperToolsSupport.ImageResource(name: "photo-petunia-axillaris", bundle: resourceBundle)

    /// The "photo-petunia-integrifolia" asset catalog image resource.
    static let photoPetuniaIntegrifolia = DeveloperToolsSupport.ImageResource(name: "photo-petunia-integrifolia", bundle: resourceBundle)

    /// The "photo-phalaenopsis-amabilis" asset catalog image resource.
    static let photoPhalaenopsisAmabilis = DeveloperToolsSupport.ImageResource(name: "photo-phalaenopsis-amabilis", bundle: resourceBundle)

    /// The "photo-phalaenopsis-equestris" asset catalog image resource.
    static let photoPhalaenopsisEquestris = DeveloperToolsSupport.ImageResource(name: "photo-phalaenopsis-equestris", bundle: resourceBundle)

    /// The "photo-phalaenopsis-hybrid" asset catalog image resource.
    static let photoPhalaenopsisHybrid = DeveloperToolsSupport.ImageResource(name: "photo-phalaenopsis-hybrid", bundle: resourceBundle)

    /// The "photo-phalaenopsis-schilleriana" asset catalog image resource.
    static let photoPhalaenopsisSchilleriana = DeveloperToolsSupport.ImageResource(name: "photo-phalaenopsis-schilleriana", bundle: resourceBundle)

    /// The "photo-phaseolus-vulgaris" asset catalog image resource.
    static let photoPhaseolusVulgaris = DeveloperToolsSupport.ImageResource(name: "photo-phaseolus-vulgaris", bundle: resourceBundle)

    /// The "photo-philodendron-erubescens" asset catalog image resource.
    static let photoPhilodendronErubescens = DeveloperToolsSupport.ImageResource(name: "photo-philodendron-erubescens", bundle: resourceBundle)

    /// The "photo-philodendron-gloriosum" asset catalog image resource.
    static let photoPhilodendronGloriosum = DeveloperToolsSupport.ImageResource(name: "photo-philodendron-gloriosum", bundle: resourceBundle)

    /// The "photo-philodendron-hederaceum" asset catalog image resource.
    static let photoPhilodendronHederaceum = DeveloperToolsSupport.ImageResource(name: "photo-philodendron-hederaceum", bundle: resourceBundle)

    /// The "photo-philodendron-melanochrysum" asset catalog image resource.
    static let photoPhilodendronMelanochrysum = DeveloperToolsSupport.ImageResource(name: "photo-philodendron-melanochrysum", bundle: resourceBundle)

    /// The "photo-philodendron-verrucosum" asset catalog image resource.
    static let photoPhilodendronVerrucosum = DeveloperToolsSupport.ImageResource(name: "photo-philodendron-verrucosum", bundle: resourceBundle)

    /// The "photo-phyllanthus-emblica" asset catalog image resource.
    static let photoPhyllanthusEmblica = DeveloperToolsSupport.ImageResource(name: "photo-phyllanthus-emblica", bundle: resourceBundle)

    /// The "photo-phyllostachys-aurea" asset catalog image resource.
    static let photoPhyllostachysAurea = DeveloperToolsSupport.ImageResource(name: "photo-phyllostachys-aurea", bundle: resourceBundle)

    /// The "photo-pilea-peperomioides" asset catalog image resource.
    static let photoPileaPeperomioides = DeveloperToolsSupport.ImageResource(name: "photo-pilea-peperomioides", bundle: resourceBundle)

    /// The "photo-piper-betle" asset catalog image resource.
    static let photoPiperBetle = DeveloperToolsSupport.ImageResource(name: "photo-piper-betle", bundle: resourceBundle)

    /// The "photo-pistia-stratiotes" asset catalog image resource.
    static let photoPistiaStratiotes = DeveloperToolsSupport.ImageResource(name: "photo-pistia-stratiotes", bundle: resourceBundle)

    /// The "photo-pisum-sativum" asset catalog image resource.
    static let photoPisumSativum = DeveloperToolsSupport.ImageResource(name: "photo-pisum-sativum", bundle: resourceBundle)

    /// The "photo-plantago-major" asset catalog image resource.
    static let photoPlantagoMajor = DeveloperToolsSupport.ImageResource(name: "photo-plantago-major", bundle: resourceBundle)

    /// The "photo-platycerium-alcicorne" asset catalog image resource.
    static let photoPlatyceriumAlcicorne = DeveloperToolsSupport.ImageResource(name: "photo-platycerium-alcicorne", bundle: resourceBundle)

    /// The "photo-platycerium-bifurcatum" asset catalog image resource.
    static let photoPlatyceriumBifurcatum = DeveloperToolsSupport.ImageResource(name: "photo-platycerium-bifurcatum", bundle: resourceBundle)

    /// The "photo-platycerium-superbum" asset catalog image resource.
    static let photoPlatyceriumSuperbum = DeveloperToolsSupport.ImageResource(name: "photo-platycerium-superbum", bundle: resourceBundle)

    /// The "photo-platycladus-orientalis" asset catalog image resource.
    static let photoPlatycladusOrientalis = DeveloperToolsSupport.ImageResource(name: "photo-platycladus-orientalis", bundle: resourceBundle)

    /// The "photo-plectranthus-scutellarioides" asset catalog image resource.
    static let photoPlectranthusScutellarioides = DeveloperToolsSupport.ImageResource(name: "photo-plectranthus-scutellarioides", bundle: resourceBundle)

    /// The "photo-plumbago" asset catalog image resource.
    static let photoPlumbago = DeveloperToolsSupport.ImageResource(name: "photo-plumbago", bundle: resourceBundle)

    /// The "photo-plumeria-alba" asset catalog image resource.
    static let photoPlumeriaAlba = DeveloperToolsSupport.ImageResource(name: "photo-plumeria-alba", bundle: resourceBundle)

    /// The "photo-plumeria-obtusa" asset catalog image resource.
    static let photoPlumeriaObtusa = DeveloperToolsSupport.ImageResource(name: "photo-plumeria-obtusa", bundle: resourceBundle)

    /// The "photo-plumeria-rubra" asset catalog image resource.
    static let photoPlumeriaRubra = DeveloperToolsSupport.ImageResource(name: "photo-plumeria-rubra", bundle: resourceBundle)

    /// The "photo-poinsettia" asset catalog image resource.
    static let photoPoinsettia = DeveloperToolsSupport.ImageResource(name: "photo-poinsettia", bundle: resourceBundle)

    /// The "photo-pontederia-crassipes" asset catalog image resource.
    static let photoPontederiaCrassipes = DeveloperToolsSupport.ImageResource(name: "photo-pontederia-crassipes", bundle: resourceBundle)

    /// The "photo-portulaca-grandiflora" asset catalog image resource.
    static let photoPortulacaGrandiflora = DeveloperToolsSupport.ImageResource(name: "photo-portulaca-grandiflora", bundle: resourceBundle)

    /// The "photo-portulaca-oleracea" asset catalog image resource.
    static let photoPortulacaOleracea = DeveloperToolsSupport.ImageResource(name: "photo-portulaca-oleracea", bundle: resourceBundle)

    /// The "photo-portulacaria-afra" asset catalog image resource.
    static let photoPortulacariaAfra = DeveloperToolsSupport.ImageResource(name: "photo-portulacaria-afra", bundle: resourceBundle)

    /// The "photo-prunella-vulgaris" asset catalog image resource.
    static let photoPrunellaVulgaris = DeveloperToolsSupport.ImageResource(name: "photo-prunella-vulgaris", bundle: resourceBundle)

    /// The "photo-prunus-armeniaca" asset catalog image resource.
    static let photoPrunusArmeniaca = DeveloperToolsSupport.ImageResource(name: "photo-prunus-armeniaca", bundle: resourceBundle)

    /// The "photo-prunus-campanulata" asset catalog image resource.
    static let photoPrunusCampanulata = DeveloperToolsSupport.ImageResource(name: "photo-prunus-campanulata", bundle: resourceBundle)

    /// The "photo-prunus-domestica" asset catalog image resource.
    static let photoPrunusDomestica = DeveloperToolsSupport.ImageResource(name: "photo-prunus-domestica", bundle: resourceBundle)

    /// The "photo-prunus-persica" asset catalog image resource.
    static let photoPrunusPersica = DeveloperToolsSupport.ImageResource(name: "photo-prunus-persica", bundle: resourceBundle)

    /// The "photo-prunus-serrulata" asset catalog image resource.
    static let photoPrunusSerrulata = DeveloperToolsSupport.ImageResource(name: "photo-prunus-serrulata", bundle: resourceBundle)

    /// The "photo-prunus-yedoensis" asset catalog image resource.
    static let photoPrunusYedoensis = DeveloperToolsSupport.ImageResource(name: "photo-prunus-yedoensis", bundle: resourceBundle)

    /// The "photo-psidium-guajava" asset catalog image resource.
    static let photoPsidiumGuajava = DeveloperToolsSupport.ImageResource(name: "photo-psidium-guajava", bundle: resourceBundle)

    /// The "photo-punica-granatum" asset catalog image resource.
    static let photoPunicaGranatum = DeveloperToolsSupport.ImageResource(name: "photo-punica-granatum", bundle: resourceBundle)

    /// The "photo-purple-shamrock" asset catalog image resource.
    static let photoPurpleShamrock = DeveloperToolsSupport.ImageResource(name: "photo-purple-shamrock", bundle: resourceBundle)

    /// The "photo-pyrus-communis" asset catalog image resource.
    static let photoPyrusCommunis = DeveloperToolsSupport.ImageResource(name: "photo-pyrus-communis", bundle: resourceBundle)

    /// The "photo-raphanus-sativus" asset catalog image resource.
    static let photoRaphanusSativus = DeveloperToolsSupport.ImageResource(name: "photo-raphanus-sativus", bundle: resourceBundle)

    /// The "photo-rhaphidophora-tetrasperma" asset catalog image resource.
    static let photoRhaphidophoraTetrasperma = DeveloperToolsSupport.ImageResource(name: "photo-rhaphidophora-tetrasperma", bundle: resourceBundle)

    /// The "photo-rhapis-excelsa" asset catalog image resource.
    static let photoRhapisExcelsa = DeveloperToolsSupport.ImageResource(name: "photo-rhapis-excelsa", bundle: resourceBundle)

    /// The "photo-rhododendron-arboreum" asset catalog image resource.
    static let photoRhododendronArboreum = DeveloperToolsSupport.ImageResource(name: "photo-rhododendron-arboreum", bundle: resourceBundle)

    /// The "photo-rhododendron-indicum" asset catalog image resource.
    static let photoRhododendronIndicum = DeveloperToolsSupport.ImageResource(name: "photo-rhododendron-indicum", bundle: resourceBundle)

    /// The "photo-rhododendron-luteum" asset catalog image resource.
    static let photoRhododendronLuteum = DeveloperToolsSupport.ImageResource(name: "photo-rhododendron-luteum", bundle: resourceBundle)

    /// The "photo-rhododendron-molle" asset catalog image resource.
    static let photoRhododendronMolle = DeveloperToolsSupport.ImageResource(name: "photo-rhododendron-molle", bundle: resourceBundle)

    /// The "photo-rhododendron-ponticum" asset catalog image resource.
    static let photoRhododendronPonticum = DeveloperToolsSupport.ImageResource(name: "photo-rhododendron-ponticum", bundle: resourceBundle)

    /// The "photo-rhododendron-simsii" asset catalog image resource.
    static let photoRhododendronSimsii = DeveloperToolsSupport.ImageResource(name: "photo-rhododendron-simsii", bundle: resourceBundle)

    /// The "photo-rosa-banksiae" asset catalog image resource.
    static let photoRosaBanksiae = DeveloperToolsSupport.ImageResource(name: "photo-rosa-banksiae", bundle: resourceBundle)

    /// The "photo-rosa-canina" asset catalog image resource.
    static let photoRosaCanina = DeveloperToolsSupport.ImageResource(name: "photo-rosa-canina", bundle: resourceBundle)

    /// The "photo-rosa-chinensis" asset catalog image resource.
    static let photoRosaChinensis = DeveloperToolsSupport.ImageResource(name: "photo-rosa-chinensis", bundle: resourceBundle)

    /// The "photo-rosa-damascena" asset catalog image resource.
    static let photoRosaDamascena = DeveloperToolsSupport.ImageResource(name: "photo-rosa-damascena", bundle: resourceBundle)

    /// The "photo-rosa-gallica" asset catalog image resource.
    static let photoRosaGallica = DeveloperToolsSupport.ImageResource(name: "photo-rosa-gallica", bundle: resourceBundle)

    /// The "photo-rosa-multiflora" asset catalog image resource.
    static let photoRosaMultiflora = DeveloperToolsSupport.ImageResource(name: "photo-rosa-multiflora", bundle: resourceBundle)

    /// The "photo-rosa-rugosa" asset catalog image resource.
    static let photoRosaRugosa = DeveloperToolsSupport.ImageResource(name: "photo-rosa-rugosa", bundle: resourceBundle)

    /// The "photo-rose" asset catalog image resource.
    static let photoRose = DeveloperToolsSupport.ImageResource(name: "photo-rose", bundle: resourceBundle)

    /// The "photo-rubus-fruticosus" asset catalog image resource.
    static let photoRubusFruticosus = DeveloperToolsSupport.ImageResource(name: "photo-rubus-fruticosus", bundle: resourceBundle)

    /// The "photo-rubus-idaeus" asset catalog image resource.
    static let photoRubusIdaeus = DeveloperToolsSupport.ImageResource(name: "photo-rubus-idaeus", bundle: resourceBundle)

    /// The "photo-rubus-ulmifolius" asset catalog image resource.
    static let photoRubusUlmifolius = DeveloperToolsSupport.ImageResource(name: "photo-rubus-ulmifolius", bundle: resourceBundle)

    /// The "photo-ruellia" asset catalog image resource.
    static let photoRuellia = DeveloperToolsSupport.ImageResource(name: "photo-ruellia", bundle: resourceBundle)

    /// The "photo-sago-palm" asset catalog image resource.
    static let photoSagoPalm = DeveloperToolsSupport.ImageResource(name: "photo-sago-palm", bundle: resourceBundle)

    /// The "photo-salix-babylonica" asset catalog image resource.
    static let photoSalixBabylonica = DeveloperToolsSupport.ImageResource(name: "photo-salix-babylonica", bundle: resourceBundle)

    /// The "photo-salvia-farinacea" asset catalog image resource.
    static let photoSalviaFarinacea = DeveloperToolsSupport.ImageResource(name: "photo-salvia-farinacea", bundle: resourceBundle)

    /// The "photo-salvia-hispanica" asset catalog image resource.
    static let photoSalviaHispanica = DeveloperToolsSupport.ImageResource(name: "photo-salvia-hispanica", bundle: resourceBundle)

    /// The "photo-salvia-nemorosa" asset catalog image resource.
    static let photoSalviaNemorosa = DeveloperToolsSupport.ImageResource(name: "photo-salvia-nemorosa", bundle: resourceBundle)

    /// The "photo-salvia-officinalis" asset catalog image resource.
    static let photoSalviaOfficinalis = DeveloperToolsSupport.ImageResource(name: "photo-salvia-officinalis", bundle: resourceBundle)

    /// The "photo-salvia-rosmarinus" asset catalog image resource.
    static let photoSalviaRosmarinus = DeveloperToolsSupport.ImageResource(name: "photo-salvia-rosmarinus", bundle: resourceBundle)

    /// The "photo-salvia-splendens" asset catalog image resource.
    static let photoSalviaSplendens = DeveloperToolsSupport.ImageResource(name: "photo-salvia-splendens", bundle: resourceBundle)

    /// The "photo-santalum-album" asset catalog image resource.
    static let photoSantalumAlbum = DeveloperToolsSupport.ImageResource(name: "photo-santalum-album", bundle: resourceBundle)

    /// The "photo-sarracenia-purpurea" asset catalog image resource.
    static let photoSarraceniaPurpurea = DeveloperToolsSupport.ImageResource(name: "photo-sarracenia-purpurea", bundle: resourceBundle)

    /// The "photo-schefflera-arboricola" asset catalog image resource.
    static let photoScheffleraArboricola = DeveloperToolsSupport.ImageResource(name: "photo-schefflera-arboricola", bundle: resourceBundle)

    /// The "photo-schlumbergera-russelliana" asset catalog image resource.
    static let photoSchlumbergeraRusselliana = DeveloperToolsSupport.ImageResource(name: "photo-schlumbergera-russelliana", bundle: resourceBundle)

    /// The "photo-schlumbergera-truncata" asset catalog image resource.
    static let photoSchlumbergeraTruncata = DeveloperToolsSupport.ImageResource(name: "photo-schlumbergera-truncata", bundle: resourceBundle)

    /// The "photo-sedum" asset catalog image resource.
    static let photoSedum = DeveloperToolsSupport.ImageResource(name: "photo-sedum", bundle: resourceBundle)

    /// The "photo-sedum-acre" asset catalog image resource.
    static let photoSedumAcre = DeveloperToolsSupport.ImageResource(name: "photo-sedum-acre", bundle: resourceBundle)

    /// The "photo-sedum-adolphi" asset catalog image resource.
    static let photoSedumAdolphi = DeveloperToolsSupport.ImageResource(name: "photo-sedum-adolphi", bundle: resourceBundle)

    /// The "photo-sedum-album" asset catalog image resource.
    static let photoSedumAlbum = DeveloperToolsSupport.ImageResource(name: "photo-sedum-album", bundle: resourceBundle)

    /// The "photo-sedum-morganianum" asset catalog image resource.
    static let photoSedumMorganianum = DeveloperToolsSupport.ImageResource(name: "photo-sedum-morganianum", bundle: resourceBundle)

    /// The "photo-sedum-rubrotinctum" asset catalog image resource.
    static let photoSedumRubrotinctum = DeveloperToolsSupport.ImageResource(name: "photo-sedum-rubrotinctum", bundle: resourceBundle)

    /// The "photo-selenicereus-costaricensis" asset catalog image resource.
    static let photoSelenicereusCostaricensis = DeveloperToolsSupport.ImageResource(name: "photo-selenicereus-costaricensis", bundle: resourceBundle)

    /// The "photo-selenicereus-undatus" asset catalog image resource.
    static let photoSelenicereusUndatus = DeveloperToolsSupport.ImageResource(name: "photo-selenicereus-undatus", bundle: resourceBundle)

    /// The "photo-shatavari" asset catalog image resource.
    static let photoShatavari = DeveloperToolsSupport.ImageResource(name: "photo-shatavari", bundle: resourceBundle)

    /// The "photo-solanum-lycopersicum" asset catalog image resource.
    static let photoSolanumLycopersicum = DeveloperToolsSupport.ImageResource(name: "photo-solanum-lycopersicum", bundle: resourceBundle)

    /// The "photo-solanum-melongena" asset catalog image resource.
    static let photoSolanumMelongena = DeveloperToolsSupport.ImageResource(name: "photo-solanum-melongena", bundle: resourceBundle)

    /// The "photo-solanum-tuberosum" asset catalog image resource.
    static let photoSolanumTuberosum = DeveloperToolsSupport.ImageResource(name: "photo-solanum-tuberosum", bundle: resourceBundle)

    /// The "photo-spathiphyllum-floribundum" asset catalog image resource.
    static let photoSpathiphyllumFloribundum = DeveloperToolsSupport.ImageResource(name: "photo-spathiphyllum-floribundum", bundle: resourceBundle)

    /// The "photo-spathiphyllum-wallisii" asset catalog image resource.
    static let photoSpathiphyllumWallisii = DeveloperToolsSupport.ImageResource(name: "photo-spathiphyllum-wallisii", bundle: resourceBundle)

    /// The "photo-spinacia-oleracea" asset catalog image resource.
    static let photoSpinaciaOleracea = DeveloperToolsSupport.ImageResource(name: "photo-spinacia-oleracea", bundle: resourceBundle)

    /// The "photo-stevia-rebaudiana" asset catalog image resource.
    static let photoSteviaRebaudiana = DeveloperToolsSupport.ImageResource(name: "photo-stevia-rebaudiana", bundle: resourceBundle)

    /// The "photo-strelitzia-nicolai" asset catalog image resource.
    static let photoStrelitziaNicolai = DeveloperToolsSupport.ImageResource(name: "photo-strelitzia-nicolai", bundle: resourceBundle)

    /// The "photo-strelitzia-reginae" asset catalog image resource.
    static let photoStrelitziaReginae = DeveloperToolsSupport.ImageResource(name: "photo-strelitzia-reginae", bundle: resourceBundle)

    /// The "photo-streptocarpus-ionanthus" asset catalog image resource.
    static let photoStreptocarpusIonanthus = DeveloperToolsSupport.ImageResource(name: "photo-streptocarpus-ionanthus", bundle: resourceBundle)

    /// The "photo-stromanthe-sanguinea" asset catalog image resource.
    static let photoStromantheSanguinea = DeveloperToolsSupport.ImageResource(name: "photo-stromanthe-sanguinea", bundle: resourceBundle)

    /// The "photo-succulents" asset catalog image resource.
    static let photoSucculents = DeveloperToolsSupport.ImageResource(name: "photo-succulents", bundle: resourceBundle)

    /// The "photo-sunflower" asset catalog image resource.
    static let photoSunflower = DeveloperToolsSupport.ImageResource(name: "photo-sunflower", bundle: resourceBundle)

    /// The "photo-sweet-potato-vine" asset catalog image resource.
    static let photoSweetPotatoVine = DeveloperToolsSupport.ImageResource(name: "photo-sweet-potato-vine", bundle: resourceBundle)

    /// The "photo-symphytum-officinale" asset catalog image resource.
    static let photoSymphytumOfficinale = DeveloperToolsSupport.ImageResource(name: "photo-symphytum-officinale", bundle: resourceBundle)

    /// The "photo-syngonium-podophyllum" asset catalog image resource.
    static let photoSyngoniumPodophyllum = DeveloperToolsSupport.ImageResource(name: "photo-syngonium-podophyllum", bundle: resourceBundle)

    /// The "photo-syzygium-cumini" asset catalog image resource.
    static let photoSyzygiumCumini = DeveloperToolsSupport.ImageResource(name: "photo-syzygium-cumini", bundle: resourceBundle)

    /// The "photo-tagetes-erecta" asset catalog image resource.
    static let photoTagetesErecta = DeveloperToolsSupport.ImageResource(name: "photo-tagetes-erecta", bundle: resourceBundle)

    /// The "photo-tagetes-patula" asset catalog image resource.
    static let photoTagetesPatula = DeveloperToolsSupport.ImageResource(name: "photo-tagetes-patula", bundle: resourceBundle)

    /// The "photo-tagetes-tenuifolia" asset catalog image resource.
    static let photoTagetesTenuifolia = DeveloperToolsSupport.ImageResource(name: "photo-tagetes-tenuifolia", bundle: resourceBundle)

    /// The "photo-thaumatophyllum-bipinnatifidum" asset catalog image resource.
    static let photoThaumatophyllumBipinnatifidum = DeveloperToolsSupport.ImageResource(name: "photo-thaumatophyllum-bipinnatifidum", bundle: resourceBundle)

    /// The "photo-thuja-occidentalis" asset catalog image resource.
    static let photoThujaOccidentalis = DeveloperToolsSupport.ImageResource(name: "photo-thuja-occidentalis", bundle: resourceBundle)

    /// The "photo-thuja-plicata" asset catalog image resource.
    static let photoThujaPlicata = DeveloperToolsSupport.ImageResource(name: "photo-thuja-plicata", bundle: resourceBundle)

    /// The "photo-thymus-citriodorus" asset catalog image resource.
    static let photoThymusCitriodorus = DeveloperToolsSupport.ImageResource(name: "photo-thymus-citriodorus", bundle: resourceBundle)

    /// The "photo-thymus-praecox" asset catalog image resource.
    static let photoThymusPraecox = DeveloperToolsSupport.ImageResource(name: "photo-thymus-praecox", bundle: resourceBundle)

    /// The "photo-thymus-vulgaris" asset catalog image resource.
    static let photoThymusVulgaris = DeveloperToolsSupport.ImageResource(name: "photo-thymus-vulgaris", bundle: resourceBundle)

    /// The "photo-tillandsia-aeranthos" asset catalog image resource.
    static let photoTillandsiaAeranthos = DeveloperToolsSupport.ImageResource(name: "photo-tillandsia-aeranthos", bundle: resourceBundle)

    /// The "photo-tillandsia-cyanea" asset catalog image resource.
    static let photoTillandsiaCyanea = DeveloperToolsSupport.ImageResource(name: "photo-tillandsia-cyanea", bundle: resourceBundle)

    /// The "photo-tillandsia-ionantha" asset catalog image resource.
    static let photoTillandsiaIonantha = DeveloperToolsSupport.ImageResource(name: "photo-tillandsia-ionantha", bundle: resourceBundle)

    /// The "photo-tillandsia-usneoides" asset catalog image resource.
    static let photoTillandsiaUsneoides = DeveloperToolsSupport.ImageResource(name: "photo-tillandsia-usneoides", bundle: resourceBundle)

    /// The "photo-tillandsia-xerographica" asset catalog image resource.
    static let photoTillandsiaXerographica = DeveloperToolsSupport.ImageResource(name: "photo-tillandsia-xerographica", bundle: resourceBundle)

    /// The "photo-tinospora-cordifolia" asset catalog image resource.
    static let photoTinosporaCordifolia = DeveloperToolsSupport.ImageResource(name: "photo-tinospora-cordifolia", bundle: resourceBundle)

    /// The "photo-tomato" asset catalog image resource.
    static let photoTomato = DeveloperToolsSupport.ImageResource(name: "photo-tomato", bundle: resourceBundle)

    /// The "photo-torenia" asset catalog image resource.
    static let photoTorenia = DeveloperToolsSupport.ImageResource(name: "photo-torenia", bundle: resourceBundle)

    /// The "photo-trachyspermum-ammi" asset catalog image resource.
    static let photoTrachyspermumAmmi = DeveloperToolsSupport.ImageResource(name: "photo-trachyspermum-ammi", bundle: resourceBundle)

    /// The "photo-tradescantia-zebrina" asset catalog image resource.
    static let photoTradescantiaZebrina = DeveloperToolsSupport.ImageResource(name: "photo-tradescantia-zebrina", bundle: resourceBundle)

    /// The "photo-trifolium-pratense" asset catalog image resource.
    static let photoTrifoliumPratense = DeveloperToolsSupport.ImageResource(name: "photo-trifolium-pratense", bundle: resourceBundle)

    /// The "photo-trifolium-repens" asset catalog image resource.
    static let photoTrifoliumRepens = DeveloperToolsSupport.ImageResource(name: "photo-trifolium-repens", bundle: resourceBundle)

    /// The "photo-trigonella-foenum-graecum" asset catalog image resource.
    static let photoTrigonellaFoenumGraecum = DeveloperToolsSupport.ImageResource(name: "photo-trigonella-foenum-graecum", bundle: resourceBundle)

    /// The "photo-tropaeolum-majus" asset catalog image resource.
    static let photoTropaeolumMajus = DeveloperToolsSupport.ImageResource(name: "photo-tropaeolum-majus", bundle: resourceBundle)

    /// The "photo-tulipa-clusiana" asset catalog image resource.
    static let photoTulipaClusiana = DeveloperToolsSupport.ImageResource(name: "photo-tulipa-clusiana", bundle: resourceBundle)

    /// The "photo-tulipa-gesneriana" asset catalog image resource.
    static let photoTulipaGesneriana = DeveloperToolsSupport.ImageResource(name: "photo-tulipa-gesneriana", bundle: resourceBundle)

    /// The "photo-tulipa-sylvestris" asset catalog image resource.
    static let photoTulipaSylvestris = DeveloperToolsSupport.ImageResource(name: "photo-tulipa-sylvestris", bundle: resourceBundle)

    /// The "photo-typha-angustifolia" asset catalog image resource.
    static let photoTyphaAngustifolia = DeveloperToolsSupport.ImageResource(name: "photo-typha-angustifolia", bundle: resourceBundle)

    /// The "photo-typha-latifolia" asset catalog image resource.
    static let photoTyphaLatifolia = DeveloperToolsSupport.ImageResource(name: "photo-typha-latifolia", bundle: resourceBundle)

    /// The "photo-vaccinium-corymbosum" asset catalog image resource.
    static let photoVacciniumCorymbosum = DeveloperToolsSupport.ImageResource(name: "photo-vaccinium-corymbosum", bundle: resourceBundle)

    /// The "photo-vanda-coerulea" asset catalog image resource.
    static let photoVandaCoerulea = DeveloperToolsSupport.ImageResource(name: "photo-vanda-coerulea", bundle: resourceBundle)

    /// The "photo-verbena" asset catalog image resource.
    static let photoVerbena = DeveloperToolsSupport.ImageResource(name: "photo-verbena", bundle: resourceBundle)

    /// The "photo-vigna-radiata" asset catalog image resource.
    static let photoVignaRadiata = DeveloperToolsSupport.ImageResource(name: "photo-vigna-radiata", bundle: resourceBundle)

    /// The "photo-vigna-unguiculata" asset catalog image resource.
    static let photoVignaUnguiculata = DeveloperToolsSupport.ImageResource(name: "photo-vigna-unguiculata", bundle: resourceBundle)

    /// The "photo-vinca-major" asset catalog image resource.
    static let photoVincaMajor = DeveloperToolsSupport.ImageResource(name: "photo-vinca-major", bundle: resourceBundle)

    /// The "photo-vinca-minor" asset catalog image resource.
    static let photoVincaMinor = DeveloperToolsSupport.ImageResource(name: "photo-vinca-minor", bundle: resourceBundle)

    /// The "photo-viola" asset catalog image resource.
    static let photoViola = DeveloperToolsSupport.ImageResource(name: "photo-viola", bundle: resourceBundle)

    /// The "photo-viola-cornuta" asset catalog image resource.
    static let photoViolaCornuta = DeveloperToolsSupport.ImageResource(name: "photo-viola-cornuta", bundle: resourceBundle)

    /// The "photo-viola-odorata" asset catalog image resource.
    static let photoViolaOdorata = DeveloperToolsSupport.ImageResource(name: "photo-viola-odorata", bundle: resourceBundle)

    /// The "photo-viola-tricolor" asset catalog image resource.
    static let photoViolaTricolor = DeveloperToolsSupport.ImageResource(name: "photo-viola-tricolor", bundle: resourceBundle)

    /// The "photo-viola-wittrockiana" asset catalog image resource.
    static let photoViolaWittrockiana = DeveloperToolsSupport.ImageResource(name: "photo-viola-wittrockiana", bundle: resourceBundle)

    /// The "photo-vitis-vinifera" asset catalog image resource.
    static let photoVitisVinifera = DeveloperToolsSupport.ImageResource(name: "photo-vitis-vinifera", bundle: resourceBundle)

    /// The "photo-vriesea-splendens" asset catalog image resource.
    static let photoVrieseaSplendens = DeveloperToolsSupport.ImageResource(name: "photo-vriesea-splendens", bundle: resourceBundle)

    /// The "photo-wheatgrass" asset catalog image resource.
    static let photoWheatgrass = DeveloperToolsSupport.ImageResource(name: "photo-wheatgrass", bundle: resourceBundle)

    /// The "photo-wisteria-floribunda" asset catalog image resource.
    static let photoWisteriaFloribunda = DeveloperToolsSupport.ImageResource(name: "photo-wisteria-floribunda", bundle: resourceBundle)

    /// The "photo-wisteria-sinensis" asset catalog image resource.
    static let photoWisteriaSinensis = DeveloperToolsSupport.ImageResource(name: "photo-wisteria-sinensis", bundle: resourceBundle)

    /// The "photo-withania-somnifera" asset catalog image resource.
    static let photoWithaniaSomnifera = DeveloperToolsSupport.ImageResource(name: "photo-withania-somnifera", bundle: resourceBundle)

    /// The "photo-yucca-elephantipes" asset catalog image resource.
    static let photoYuccaElephantipes = DeveloperToolsSupport.ImageResource(name: "photo-yucca-elephantipes", bundle: resourceBundle)

    /// The "photo-zamia-furfuracea" asset catalog image resource.
    static let photoZamiaFurfuracea = DeveloperToolsSupport.ImageResource(name: "photo-zamia-furfuracea", bundle: resourceBundle)

    /// The "photo-zamioculcas-zamiifolia" asset catalog image resource.
    static let photoZamioculcasZamiifolia = DeveloperToolsSupport.ImageResource(name: "photo-zamioculcas-zamiifolia", bundle: resourceBundle)

    /// The "photo-zea-mays" asset catalog image resource.
    static let photoZeaMays = DeveloperToolsSupport.ImageResource(name: "photo-zea-mays", bundle: resourceBundle)

    /// The "photo-zingiber-officinale" asset catalog image resource.
    static let photoZingiberOfficinale = DeveloperToolsSupport.ImageResource(name: "photo-zingiber-officinale", bundle: resourceBundle)

    /// The "photo-zinnia-angustifolia" asset catalog image resource.
    static let photoZinniaAngustifolia = DeveloperToolsSupport.ImageResource(name: "photo-zinnia-angustifolia", bundle: resourceBundle)

    /// The "photo-zinnia-elegans" asset catalog image resource.
    static let photoZinniaElegans = DeveloperToolsSupport.ImageResource(name: "photo-zinnia-elegans", bundle: resourceBundle)

    /// The "photo-zinnia-peruviana" asset catalog image resource.
    static let photoZinniaPeruviana = DeveloperToolsSupport.ImageResource(name: "photo-zinnia-peruviana", bundle: resourceBundle)

    /// The "photo-ziziphus-jujuba" asset catalog image resource.
    static let photoZiziphusJujuba = DeveloperToolsSupport.ImageResource(name: "photo-ziziphus-jujuba", bundle: resourceBundle)

    /// The "photo-ziziphus-mauritiana" asset catalog image resource.
    static let photoZiziphusMauritiana = DeveloperToolsSupport.ImageResource(name: "photo-ziziphus-mauritiana", bundle: resourceBundle)

    /// The "photo-zoysia-japonica" asset catalog image resource.
    static let photoZoysiaJaponica = DeveloperToolsSupport.ImageResource(name: "photo-zoysia-japonica", bundle: resourceBundle)

    /// The "photo-zoysia-matrella" asset catalog image resource.
    static let photoZoysiaMatrella = DeveloperToolsSupport.ImageResource(name: "photo-zoysia-matrella", bundle: resourceBundle)

    /// The "plant-aloeVera-affected" asset catalog image resource.
    static let plantAloeVeraAffected = DeveloperToolsSupport.ImageResource(name: "plant-aloeVera-affected", bundle: resourceBundle)

    /// The "plant-aloeVera-healthy" asset catalog image resource.
    static let plantAloeVeraHealthy = DeveloperToolsSupport.ImageResource(name: "plant-aloeVera-healthy", bundle: resourceBundle)

    /// The "plant-aloeVera-recovering" asset catalog image resource.
    static let plantAloeVeraRecovering = DeveloperToolsSupport.ImageResource(name: "plant-aloeVera-recovering", bundle: resourceBundle)

    /// The "plant-fern-affected" asset catalog image resource.
    static let plantFernAffected = DeveloperToolsSupport.ImageResource(name: "plant-fern-affected", bundle: resourceBundle)

    /// The "plant-fern-healthy" asset catalog image resource.
    static let plantFernHealthy = DeveloperToolsSupport.ImageResource(name: "plant-fern-healthy", bundle: resourceBundle)

    /// The "plant-fern-recovering" asset catalog image resource.
    static let plantFernRecovering = DeveloperToolsSupport.ImageResource(name: "plant-fern-recovering", bundle: resourceBundle)

    /// The "plant-moneyPlant-affected" asset catalog image resource.
    static let plantMoneyPlantAffected = DeveloperToolsSupport.ImageResource(name: "plant-moneyPlant-affected", bundle: resourceBundle)

    /// The "plant-moneyPlant-healthy" asset catalog image resource.
    static let plantMoneyPlantHealthy = DeveloperToolsSupport.ImageResource(name: "plant-moneyPlant-healthy", bundle: resourceBundle)

    /// The "plant-moneyPlant-pot" asset catalog image resource.
    static let plantMoneyPlantPot = DeveloperToolsSupport.ImageResource(name: "plant-moneyPlant-pot", bundle: resourceBundle)

    /// The "plant-moneyPlant-recovering" asset catalog image resource.
    static let plantMoneyPlantRecovering = DeveloperToolsSupport.ImageResource(name: "plant-moneyPlant-recovering", bundle: resourceBundle)

    /// The "plant-peaceLily-affected" asset catalog image resource.
    static let plantPeaceLilyAffected = DeveloperToolsSupport.ImageResource(name: "plant-peaceLily-affected", bundle: resourceBundle)

    /// The "plant-peaceLily-healthy" asset catalog image resource.
    static let plantPeaceLilyHealthy = DeveloperToolsSupport.ImageResource(name: "plant-peaceLily-healthy", bundle: resourceBundle)

    /// The "plant-peaceLily-recovering" asset catalog image resource.
    static let plantPeaceLilyRecovering = DeveloperToolsSupport.ImageResource(name: "plant-peaceLily-recovering", bundle: resourceBundle)

    /// The "plant-snakePlant-affected" asset catalog image resource.
    static let plantSnakePlantAffected = DeveloperToolsSupport.ImageResource(name: "plant-snakePlant-affected", bundle: resourceBundle)

    /// The "plant-snakePlant-healthy" asset catalog image resource.
    static let plantSnakePlantHealthy = DeveloperToolsSupport.ImageResource(name: "plant-snakePlant-healthy", bundle: resourceBundle)

    /// The "plant-snakePlant-recovering" asset catalog image resource.
    static let plantSnakePlantRecovering = DeveloperToolsSupport.ImageResource(name: "plant-snakePlant-recovering", bundle: resourceBundle)

    /// The "plant-tomato-affected" asset catalog image resource.
    static let plantTomatoAffected = DeveloperToolsSupport.ImageResource(name: "plant-tomato-affected", bundle: resourceBundle)

    /// The "plant-tomato-healthy" asset catalog image resource.
    static let plantTomatoHealthy = DeveloperToolsSupport.ImageResource(name: "plant-tomato-healthy", bundle: resourceBundle)

    /// The "plant-tomato-recovering" asset catalog image resource.
    static let plantTomatoRecovering = DeveloperToolsSupport.ImageResource(name: "plant-tomato-recovering", bundle: resourceBundle)

    /// The "plant-tulsi-affected" asset catalog image resource.
    static let plantTulsiAffected = DeveloperToolsSupport.ImageResource(name: "plant-tulsi-affected", bundle: resourceBundle)

    /// The "plant-tulsi-healthy" asset catalog image resource.
    static let plantTulsiHealthy = DeveloperToolsSupport.ImageResource(name: "plant-tulsi-healthy", bundle: resourceBundle)

    /// The "plant-tulsi-recovering" asset catalog image resource.
    static let plantTulsiRecovering = DeveloperToolsSupport.ImageResource(name: "plant-tulsi-recovering", bundle: resourceBundle)

    /// The "pot-peaceLily-affected" asset catalog image resource.
    static let potPeaceLilyAffected = DeveloperToolsSupport.ImageResource(name: "pot-peaceLily-affected", bundle: resourceBundle)

    /// The "pot-peaceLily-healthy" asset catalog image resource.
    static let potPeaceLilyHealthy = DeveloperToolsSupport.ImageResource(name: "pot-peaceLily-healthy", bundle: resourceBundle)

    /// The "pot-peaceLily-recovering" asset catalog image resource.
    static let potPeaceLilyRecovering = DeveloperToolsSupport.ImageResource(name: "pot-peaceLily-recovering", bundle: resourceBundle)

    /// The "scrap-carrot" asset catalog image resource.
    static let scrapCarrot = DeveloperToolsSupport.ImageResource(name: "scrap-carrot", bundle: resourceBundle)

    /// The "scrap-leaf" asset catalog image resource.
    static let scrapLeaf = DeveloperToolsSupport.ImageResource(name: "scrap-leaf", bundle: resourceBundle)

    /// The "scrap-peel" asset catalog image resource.
    static let scrapPeel = DeveloperToolsSupport.ImageResource(name: "scrap-peel", bundle: resourceBundle)

    /// The "scrap-shell" asset catalog image resource.
    static let scrapShell = DeveloperToolsSupport.ImageResource(name: "scrap-shell", bundle: resourceBundle)

}

// MARK: - Color Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    /// The "AccentColor" asset catalog color.
    static var accent: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    /// The "LaunchBackground" asset catalog color.
    static var launchBackground: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .launchBackground)
#else
        .init()
#endif
    }

    /// The "PlantPotCream" asset catalog color.
    static var plantPotCream: AppKit.NSColor {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantPotCream)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    /// The "AccentColor" asset catalog color.
    static var accent: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .accent)
#else
        .init()
#endif
    }

    /// The "LaunchBackground" asset catalog color.
    static var launchBackground: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .launchBackground)
#else
        .init()
#endif
    }

    /// The "PlantPotCream" asset catalog color.
    static var plantPotCream: UIKit.UIColor {
#if !os(watchOS)
        .init(resource: .plantPotCream)
#else
        .init()
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    /// The "AccentColor" asset catalog color.
    static var accent: SwiftUI.Color { .init(.accent) }

    /// The "LaunchBackground" asset catalog color.
    static var launchBackground: SwiftUI.Color { .init(.launchBackground) }

    /// The "PlantPotCream" asset catalog color.
    static var plantPotCream: SwiftUI.Color { .init(.plantPotCream) }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    /// The "AccentColor" asset catalog color.
    static var accent: SwiftUI.Color { .init(.accent) }

    /// The "LaunchBackground" asset catalog color.
    static var launchBackground: SwiftUI.Color { .init(.launchBackground) }

    /// The "PlantPotCream" asset catalog color.
    static var plantPotCream: SwiftUI.Color { .init(.plantPotCream) }

}
#endif

// MARK: - Image Symbol Extensions -

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    /// The "LaunchLogo" asset catalog image.
    static var launchLogo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .launchLogo)
#else
        .init()
#endif
    }

    /// The "PlantLogo" asset catalog image.
    static var plantLogo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantLogo)
#else
        .init()
#endif
    }

    /// The "PlantPotGardenLaunch" asset catalog image.
    static var plantPotGardenLaunch: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantPotGardenLaunch)
#else
        .init()
#endif
    }

    /// The "art-leaves" asset catalog image.
    static var artLeaves: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artLeaves)
#else
        .init()
#endif
    }

    /// The "art-pile" asset catalog image.
    static var artPile: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artPile)
#else
        .init()
#endif
    }

    /// The "art-wash" asset catalog image.
    static var artWash: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artWash)
#else
        .init()
#endif
    }

    /// The "art-worms" asset catalog image.
    static var artWorms: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .artWorms)
#else
        .init()
#endif
    }

    /// The "begin-plant-new" asset catalog image.
    static var beginPlantNew: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .beginPlantNew)
#else
        .init()
#endif
    }

    /// The "begin-plants-have" asset catalog image.
    static var beginPlantsHave: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .beginPlantsHave)
#else
        .init()
#endif
    }

    /// The "garden-back" asset catalog image.
    static var gardenBack: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenBack)
#else
        .init()
#endif
    }

    /// The "garden-clinic-stall" asset catalog image.
    static var gardenClinicStall: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenClinicStall)
#else
        .init()
#endif
    }

    /// The "garden-cloud" asset catalog image.
    static var gardenCloud: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenCloud)
#else
        .init()
#endif
    }

    /// The "garden-compost-station" asset catalog image.
    static var gardenCompostStation: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenCompostStation)
#else
        .init()
#endif
    }

    /// The "garden-fence-tile" asset catalog image.
    static var gardenFenceTile: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenFenceTile)
#else
        .init()
#endif
    }

    /// The "garden-front" asset catalog image.
    static var gardenFront: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenFront)
#else
        .init()
#endif
    }

    /// The "garden-front-lower" asset catalog image.
    static var gardenFrontLower: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenFrontLower)
#else
        .init()
#endif
    }

    /// The "garden-front-upper" asset catalog image.
    static var gardenFrontUpper: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenFrontUpper)
#else
        .init()
#endif
    }

    /// The "garden-gardener" asset catalog image.
    static var gardenGardener: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenGardener)
#else
        .init()
#endif
    }

    /// The "garden-gardener-basket" asset catalog image.
    static var gardenGardenerBasket: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenGardenerBasket)
#else
        .init()
#endif
    }

    /// The "garden-gardener-female" asset catalog image.
    static var gardenGardenerFemale: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenGardenerFemale)
#else
        .init()
#endif
    }

    /// The "garden-ground-lower" asset catalog image.
    static var gardenGroundLower: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenGroundLower)
#else
        .init()
#endif
    }

    /// The "garden-ground-row" asset catalog image.
    static var gardenGroundRow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenGroundRow)
#else
        .init()
#endif
    }

    /// The "garden-ground-upper" asset catalog image.
    static var gardenGroundUpper: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenGroundUpper)
#else
        .init()
#endif
    }

    /// The "garden-mid" asset catalog image.
    static var gardenMid: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenMid)
#else
        .init()
#endif
    }

    /// The "garden-mid-lower" asset catalog image.
    static var gardenMidLower: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenMidLower)
#else
        .init()
#endif
    }

    /// The "garden-mid-row" asset catalog image.
    static var gardenMidRow: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenMidRow)
#else
        .init()
#endif
    }

    /// The "garden-mid-upper" asset catalog image.
    static var gardenMidUpper: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenMidUpper)
#else
        .init()
#endif
    }

    /// The "garden-path-tile" asset catalog image.
    static var gardenPathTile: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenPathTile)
#else
        .init()
#endif
    }

    /// The "garden-path-upper" asset catalog image.
    static var gardenPathUpper: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenPathUpper)
#else
        .init()
#endif
    }

    /// The "garden-potted" asset catalog image.
    static var gardenPotted: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenPotted)
#else
        .init()
#endif
    }

    /// The "garden-station-props" asset catalog image.
    static var gardenStationProps: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenStationProps)
#else
        .init()
#endif
    }

    /// The "garden-tree1" asset catalog image.
    static var gardenTree1: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenTree1)
#else
        .init()
#endif
    }

    /// The "garden-tree2" asset catalog image.
    static var gardenTree2: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenTree2)
#else
        .init()
#endif
    }

    /// The "garden-tree3" asset catalog image.
    static var gardenTree3: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenTree3)
#else
        .init()
#endif
    }

    /// The "garden-tree4" asset catalog image.
    static var gardenTree4: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .gardenTree4)
#else
        .init()
#endif
    }

    /// The "ingredient-banana" asset catalog image.
    static var ingredientBanana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ingredientBanana)
#else
        .init()
#endif
    }

    /// The "ingredient-eggshell" asset catalog image.
    static var ingredientEggshell: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ingredientEggshell)
#else
        .init()
#endif
    }

    /// The "ingredient-onion" asset catalog image.
    static var ingredientOnion: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ingredientOnion)
#else
        .init()
#endif
    }

    /// The "ingredient-rice" asset catalog image.
    static var ingredientRice: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .ingredientRice)
#else
        .init()
#endif
    }

    /// The "jar-banana" asset catalog image.
    static var jarBanana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .jarBanana)
#else
        .init()
#endif
    }

    /// The "jar-eggshell" asset catalog image.
    static var jarEggshell: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .jarEggshell)
#else
        .init()
#endif
    }

    /// The "jar-onion" asset catalog image.
    static var jarOnion: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .jarOnion)
#else
        .init()
#endif
    }

    /// The "jar-rice" asset catalog image.
    static var jarRice: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .jarRice)
#else
        .init()
#endif
    }

    /// The "photo-abelmoschus-esculentus" asset catalog image.
    static var photoAbelmoschusEsculentus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAbelmoschusEsculentus)
#else
        .init()
#endif
    }

    /// The "photo-acer-palmatum" asset catalog image.
    static var photoAcerPalmatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAcerPalmatum)
#else
        .init()
#endif
    }

    /// The "photo-acer-platanoides" asset catalog image.
    static var photoAcerPlatanoides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAcerPlatanoides)
#else
        .init()
#endif
    }

    /// The "photo-acer-rubrum" asset catalog image.
    static var photoAcerRubrum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAcerRubrum)
#else
        .init()
#endif
    }

    /// The "photo-acer-saccharum" asset catalog image.
    static var photoAcerSaccharum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAcerSaccharum)
#else
        .init()
#endif
    }

    /// The "photo-achillea-millefolium" asset catalog image.
    static var photoAchilleaMillefolium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAchilleaMillefolium)
#else
        .init()
#endif
    }

    /// The "photo-actinidia-chinensis" asset catalog image.
    static var photoActinidiaChinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoActinidiaChinensis)
#else
        .init()
#endif
    }

    /// The "photo-actinidia-deliciosa" asset catalog image.
    static var photoActinidiaDeliciosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoActinidiaDeliciosa)
#else
        .init()
#endif
    }

    /// The "photo-adenium-obesum" asset catalog image.
    static var photoAdeniumObesum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAdeniumObesum)
#else
        .init()
#endif
    }

    /// The "photo-adiantum-raddianum" asset catalog image.
    static var photoAdiantumRaddianum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAdiantumRaddianum)
#else
        .init()
#endif
    }

    /// The "photo-aechmea-fasciata" asset catalog image.
    static var photoAechmeaFasciata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAechmeaFasciata)
#else
        .init()
#endif
    }

    /// The "photo-african-violet" asset catalog image.
    static var photoAfricanViolet: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAfricanViolet)
#else
        .init()
#endif
    }

    /// The "photo-agave" asset catalog image.
    static var photoAgave: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAgave)
#else
        .init()
#endif
    }

    /// The "photo-agave-amica" asset catalog image.
    static var photoAgaveAmica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAgaveAmica)
#else
        .init()
#endif
    }

    /// The "photo-aglaonema" asset catalog image.
    static var photoAglaonema: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAglaonema)
#else
        .init()
#endif
    }

    /// The "photo-aglaonema-commutatum" asset catalog image.
    static var photoAglaonemaCommutatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAglaonemaCommutatum)
#else
        .init()
#endif
    }

    /// The "photo-aglaonema-costatum" asset catalog image.
    static var photoAglaonemaCostatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAglaonemaCostatum)
#else
        .init()
#endif
    }

    /// The "photo-air-plants" asset catalog image.
    static var photoAirPlants: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAirPlants)
#else
        .init()
#endif
    }

    /// The "photo-alcea-rosea" asset catalog image.
    static var photoAlceaRosea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlceaRosea)
#else
        .init()
#endif
    }

    /// The "photo-allium-cepa" asset catalog image.
    static var photoAlliumCepa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlliumCepa)
#else
        .init()
#endif
    }

    /// The "photo-allium-fistulosum" asset catalog image.
    static var photoAlliumFistulosum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlliumFistulosum)
#else
        .init()
#endif
    }

    /// The "photo-allium-porrum" asset catalog image.
    static var photoAlliumPorrum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlliumPorrum)
#else
        .init()
#endif
    }

    /// The "photo-allium-sativum" asset catalog image.
    static var photoAlliumSativum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlliumSativum)
#else
        .init()
#endif
    }

    /// The "photo-allium-schoenoprasum" asset catalog image.
    static var photoAlliumSchoenoprasum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlliumSchoenoprasum)
#else
        .init()
#endif
    }

    /// The "photo-allium-tuberosum" asset catalog image.
    static var photoAlliumTuberosum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlliumTuberosum)
#else
        .init()
#endif
    }

    /// The "photo-alocasia" asset catalog image.
    static var photoAlocasia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlocasia)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-amazonica" asset catalog image.
    static var photoAlocasiaAmazonica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlocasiaAmazonica)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-cuprea" asset catalog image.
    static var photoAlocasiaCuprea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlocasiaCuprea)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-macrorrhizos" asset catalog image.
    static var photoAlocasiaMacrorrhizos: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlocasiaMacrorrhizos)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-odora" asset catalog image.
    static var photoAlocasiaOdora: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlocasiaOdora)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-zebrina" asset catalog image.
    static var photoAlocasiaZebrina: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlocasiaZebrina)
#else
        .init()
#endif
    }

    /// The "photo-aloe-vera" asset catalog image.
    static var photoAloeVera: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAloeVera)
#else
        .init()
#endif
    }

    /// The "photo-alternanthera" asset catalog image.
    static var photoAlternanthera: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAlternanthera)
#else
        .init()
#endif
    }

    /// The "photo-amaranthus-caudatus" asset catalog image.
    static var photoAmaranthusCaudatus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAmaranthusCaudatus)
#else
        .init()
#endif
    }

    /// The "photo-amaranthus-cruentus" asset catalog image.
    static var photoAmaranthusCruentus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAmaranthusCruentus)
#else
        .init()
#endif
    }

    /// The "photo-amaranthus-tricolor" asset catalog image.
    static var photoAmaranthusTricolor: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAmaranthusTricolor)
#else
        .init()
#endif
    }

    /// The "photo-amaryllis" asset catalog image.
    static var photoAmaryllis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAmaryllis)
#else
        .init()
#endif
    }

    /// The "photo-ananas-comosus" asset catalog image.
    static var photoAnanasComosus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAnanasComosus)
#else
        .init()
#endif
    }

    /// The "photo-anethum-graveolens" asset catalog image.
    static var photoAnethumGraveolens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAnethumGraveolens)
#else
        .init()
#endif
    }

    /// The "photo-annona-squamosa" asset catalog image.
    static var photoAnnonaSquamosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAnnonaSquamosa)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-andraeanum" asset catalog image.
    static var photoAnthuriumAndraeanum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAnthuriumAndraeanum)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-clarinervium" asset catalog image.
    static var photoAnthuriumClarinervium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAnthuriumClarinervium)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-crystallinum" asset catalog image.
    static var photoAnthuriumCrystallinum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAnthuriumCrystallinum)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-scherzerianum" asset catalog image.
    static var photoAnthuriumScherzerianum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAnthuriumScherzerianum)
#else
        .init()
#endif
    }

    /// The "photo-antirrhinum-majus" asset catalog image.
    static var photoAntirrhinumMajus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAntirrhinumMajus)
#else
        .init()
#endif
    }

    /// The "photo-apium-graveolens" asset catalog image.
    static var photoApiumGraveolens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoApiumGraveolens)
#else
        .init()
#endif
    }

    /// The "photo-arnica-montana" asset catalog image.
    static var photoArnicaMontana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoArnicaMontana)
#else
        .init()
#endif
    }

    /// The "photo-artocarpus-heterophyllus" asset catalog image.
    static var photoArtocarpusHeterophyllus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoArtocarpusHeterophyllus)
#else
        .init()
#endif
    }

    /// The "photo-asparagus-officinalis" asset catalog image.
    static var photoAsparagusOfficinalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAsparagusOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-asparagus-setaceus" asset catalog image.
    static var photoAsparagusSetaceus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAsparagusSetaceus)
#else
        .init()
#endif
    }

    /// The "photo-aspidistra-elatior" asset catalog image.
    static var photoAspidistraElatior: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAspidistraElatior)
#else
        .init()
#endif
    }

    /// The "photo-asplenium-antiquum" asset catalog image.
    static var photoAspleniumAntiquum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAspleniumAntiquum)
#else
        .init()
#endif
    }

    /// The "photo-asplenium-nidus" asset catalog image.
    static var photoAspleniumNidus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAspleniumNidus)
#else
        .init()
#endif
    }

    /// The "photo-azadirachta-indica" asset catalog image.
    static var photoAzadirachtaIndica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoAzadirachtaIndica)
#else
        .init()
#endif
    }

    /// The "photo-bacopa-monnieri" asset catalog image.
    static var photoBacopaMonnieri: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBacopaMonnieri)
#else
        .init()
#endif
    }

    /// The "photo-bambusa-multiplex" asset catalog image.
    static var photoBambusaMultiplex: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBambusaMultiplex)
#else
        .init()
#endif
    }

    /// The "photo-bambusa-vulgaris" asset catalog image.
    static var photoBambusaVulgaris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBambusaVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-basella-alba" asset catalog image.
    static var photoBasellaAlba: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBasellaAlba)
#else
        .init()
#endif
    }

    /// The "photo-beans" asset catalog image.
    static var photoBeans: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBeans)
#else
        .init()
#endif
    }

    /// The "photo-beaucarnea-recurvata" asset catalog image.
    static var photoBeaucarneaRecurvata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBeaucarneaRecurvata)
#else
        .init()
#endif
    }

    /// The "photo-begonia" asset catalog image.
    static var photoBegonia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegonia)
#else
        .init()
#endif
    }

    /// The "photo-begonia-coccinea" asset catalog image.
    static var photoBegoniaCoccinea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaCoccinea)
#else
        .init()
#endif
    }

    /// The "photo-begonia-cucullata" asset catalog image.
    static var photoBegoniaCucullata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaCucullata)
#else
        .init()
#endif
    }

    /// The "photo-begonia-grandis" asset catalog image.
    static var photoBegoniaGrandis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaGrandis)
#else
        .init()
#endif
    }

    /// The "photo-begonia-maculata" asset catalog image.
    static var photoBegoniaMaculata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaMaculata)
#else
        .init()
#endif
    }

    /// The "photo-begonia-masoniana" asset catalog image.
    static var photoBegoniaMasoniana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaMasoniana)
#else
        .init()
#endif
    }

    /// The "photo-begonia-rex" asset catalog image.
    static var photoBegoniaRex: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaRex)
#else
        .init()
#endif
    }

    /// The "photo-begonia-rex-cultorum" asset catalog image.
    static var photoBegoniaRexCultorum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaRexCultorum)
#else
        .init()
#endif
    }

    /// The "photo-begonia-semperflorens" asset catalog image.
    static var photoBegoniaSemperflorens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBegoniaSemperflorens)
#else
        .init()
#endif
    }

    /// The "photo-beta-vulgaris" asset catalog image.
    static var photoBetaVulgaris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBetaVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-bonsai" asset catalog image.
    static var photoBonsai: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBonsai)
#else
        .init()
#endif
    }

    /// The "photo-bougainvillea-glabra" asset catalog image.
    static var photoBougainvilleaGlabra: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBougainvilleaGlabra)
#else
        .init()
#endif
    }

    /// The "photo-bougainvillea-spectabilis" asset catalog image.
    static var photoBougainvilleaSpectabilis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBougainvilleaSpectabilis)
#else
        .init()
#endif
    }

    /// The "photo-brassica-juncea" asset catalog image.
    static var photoBrassicaJuncea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBrassicaJuncea)
#else
        .init()
#endif
    }

    /// The "photo-brassica-napus" asset catalog image.
    static var photoBrassicaNapus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBrassicaNapus)
#else
        .init()
#endif
    }

    /// The "photo-brassica-oleracea" asset catalog image.
    static var photoBrassicaOleracea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBrassicaOleracea)
#else
        .init()
#endif
    }

    /// The "photo-brassica-rapa" asset catalog image.
    static var photoBrassicaRapa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBrassicaRapa)
#else
        .init()
#endif
    }

    /// The "photo-brassica-spp" asset catalog image.
    static var photoBrassicaSpp: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBrassicaSpp)
#else
        .init()
#endif
    }

    /// The "photo-buxus-microphylla" asset catalog image.
    static var photoBuxusMicrophylla: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBuxusMicrophylla)
#else
        .init()
#endif
    }

    /// The "photo-buxus-sempervirens" asset catalog image.
    static var photoBuxusSempervirens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoBuxusSempervirens)
#else
        .init()
#endif
    }

    /// The "photo-cabbage" asset catalog image.
    static var photoCabbage: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCabbage)
#else
        .init()
#endif
    }

    /// The "photo-cactus" asset catalog image.
    static var photoCactus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCactus)
#else
        .init()
#endif
    }

    /// The "photo-caladium-bicolor" asset catalog image.
    static var photoCaladiumBicolor: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCaladiumBicolor)
#else
        .init()
#endif
    }

    /// The "photo-calathea-orbifolia" asset catalog image.
    static var photoCalatheaOrbifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCalatheaOrbifolia)
#else
        .init()
#endif
    }

    /// The "photo-calathea-ornata" asset catalog image.
    static var photoCalatheaOrnata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCalatheaOrnata)
#else
        .init()
#endif
    }

    /// The "photo-calathea-veitchiana" asset catalog image.
    static var photoCalatheaVeitchiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCalatheaVeitchiana)
#else
        .init()
#endif
    }

    /// The "photo-calendula-officinalis" asset catalog image.
    static var photoCalendulaOfficinalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCalendulaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-camellia-japonica" asset catalog image.
    static var photoCamelliaJaponica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCamelliaJaponica)
#else
        .init()
#endif
    }

    /// The "photo-camellia-sasanqua" asset catalog image.
    static var photoCamelliaSasanqua: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCamelliaSasanqua)
#else
        .init()
#endif
    }

    /// The "photo-camellia-sinensis" asset catalog image.
    static var photoCamelliaSinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCamelliaSinensis)
#else
        .init()
#endif
    }

    /// The "photo-canna-flaccida" asset catalog image.
    static var photoCannaFlaccida: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCannaFlaccida)
#else
        .init()
#endif
    }

    /// The "photo-canna-generalis" asset catalog image.
    static var photoCannaGeneralis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCannaGeneralis)
#else
        .init()
#endif
    }

    /// The "photo-canna-glauca" asset catalog image.
    static var photoCannaGlauca: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCannaGlauca)
#else
        .init()
#endif
    }

    /// The "photo-canna-indica" asset catalog image.
    static var photoCannaIndica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCannaIndica)
#else
        .init()
#endif
    }

    /// The "photo-capsicum" asset catalog image.
    static var photoCapsicum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCapsicum)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-annuum" asset catalog image.
    static var photoCapsicumAnnuum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCapsicumAnnuum)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-baccatum" asset catalog image.
    static var photoCapsicumBaccatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCapsicumBaccatum)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-chinense" asset catalog image.
    static var photoCapsicumChinense: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCapsicumChinense)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-frutescens" asset catalog image.
    static var photoCapsicumFrutescens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCapsicumFrutescens)
#else
        .init()
#endif
    }

    /// The "photo-carex-comans" asset catalog image.
    static var photoCarexComans: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCarexComans)
#else
        .init()
#endif
    }

    /// The "photo-carex-oshimensis" asset catalog image.
    static var photoCarexOshimensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCarexOshimensis)
#else
        .init()
#endif
    }

    /// The "photo-carex-pensylvanica" asset catalog image.
    static var photoCarexPensylvanica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCarexPensylvanica)
#else
        .init()
#endif
    }

    /// The "photo-carica-papaya" asset catalog image.
    static var photoCaricaPapaya: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCaricaPapaya)
#else
        .init()
#endif
    }

    /// The "photo-carmona-retusa" asset catalog image.
    static var photoCarmonaRetusa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCarmonaRetusa)
#else
        .init()
#endif
    }

    /// The "photo-cassia-fistula" asset catalog image.
    static var photoCassiaFistula: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCassiaFistula)
#else
        .init()
#endif
    }

    /// The "photo-catharanthus-roseus" asset catalog image.
    static var photoCatharanthusRoseus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCatharanthusRoseus)
#else
        .init()
#endif
    }

    /// The "photo-catnip" asset catalog image.
    static var photoCatnip: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCatnip)
#else
        .init()
#endif
    }

    /// The "photo-cauliflower" asset catalog image.
    static var photoCauliflower: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCauliflower)
#else
        .init()
#endif
    }

    /// The "photo-celosia-argentea" asset catalog image.
    static var photoCelosiaArgentea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCelosiaArgentea)
#else
        .init()
#endif
    }

    /// The "photo-cenchrus-alopecuroides" asset catalog image.
    static var photoCenchrusAlopecuroides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCenchrusAlopecuroides)
#else
        .init()
#endif
    }

    /// The "photo-cenchrus-setaceus" asset catalog image.
    static var photoCenchrusSetaceus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCenchrusSetaceus)
#else
        .init()
#endif
    }

    /// The "photo-centella-asiatica" asset catalog image.
    static var photoCentellaAsiatica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCentellaAsiatica)
#else
        .init()
#endif
    }

    /// The "photo-ceropegia-woodii" asset catalog image.
    static var photoCeropegiaWoodii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCeropegiaWoodii)
#else
        .init()
#endif
    }

    /// The "photo-cestrum-nocturnum" asset catalog image.
    static var photoCestrumNocturnum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCestrumNocturnum)
#else
        .init()
#endif
    }

    /// The "photo-chamaedorea-elegans" asset catalog image.
    static var photoChamaedoreaElegans: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChamaedoreaElegans)
#else
        .init()
#endif
    }

    /// The "photo-chamaedorea-seifrizii" asset catalog image.
    static var photoChamaedoreaSeifrizii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChamaedoreaSeifrizii)
#else
        .init()
#endif
    }

    /// The "photo-chamaemelum-nobile" asset catalog image.
    static var photoChamaemelumNobile: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChamaemelumNobile)
#else
        .init()
#endif
    }

    /// The "photo-chives" asset catalog image.
    static var photoChives: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChives)
#else
        .init()
#endif
    }

    /// The "photo-chlorophytum-comosum" asset catalog image.
    static var photoChlorophytumComosum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChlorophytumComosum)
#else
        .init()
#endif
    }

    /// The "photo-chrysanthemum-indicum" asset catalog image.
    static var photoChrysanthemumIndicum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChrysanthemumIndicum)
#else
        .init()
#endif
    }

    /// The "photo-chrysanthemum-morifolium" asset catalog image.
    static var photoChrysanthemumMorifolium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChrysanthemumMorifolium)
#else
        .init()
#endif
    }

    /// The "photo-chrysopogon-zizanioides" asset catalog image.
    static var photoChrysopogonZizanioides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoChrysopogonZizanioides)
#else
        .init()
#endif
    }

    /// The "photo-citrus-aurantiifolia" asset catalog image.
    static var photoCitrusAurantiifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCitrusAurantiifolia)
#else
        .init()
#endif
    }

    /// The "photo-citrus-limon" asset catalog image.
    static var photoCitrusLimon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCitrusLimon)
#else
        .init()
#endif
    }

    /// The "photo-citrus-microcarpa" asset catalog image.
    static var photoCitrusMicrocarpa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCitrusMicrocarpa)
#else
        .init()
#endif
    }

    /// The "photo-citrus-reticulata" asset catalog image.
    static var photoCitrusReticulata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCitrusReticulata)
#else
        .init()
#endif
    }

    /// The "photo-citrus-sinensis" asset catalog image.
    static var photoCitrusSinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCitrusSinensis)
#else
        .init()
#endif
    }

    /// The "photo-clematis-armandii" asset catalog image.
    static var photoClematisArmandii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoClematisArmandii)
#else
        .init()
#endif
    }

    /// The "photo-clematis-florida" asset catalog image.
    static var photoClematisFlorida: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoClematisFlorida)
#else
        .init()
#endif
    }

    /// The "photo-clematis-montana" asset catalog image.
    static var photoClematisMontana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoClematisMontana)
#else
        .init()
#endif
    }

    /// The "photo-clematis-tangutica" asset catalog image.
    static var photoClematisTangutica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoClematisTangutica)
#else
        .init()
#endif
    }

    /// The "photo-clematis-vitalba" asset catalog image.
    static var photoClematisVitalba: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoClematisVitalba)
#else
        .init()
#endif
    }

    /// The "photo-clerodendrum-thomsoniae" asset catalog image.
    static var photoClerodendrumThomsoniae: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoClerodendrumThomsoniae)
#else
        .init()
#endif
    }

    /// The "photo-cocos-nucifera" asset catalog image.
    static var photoCocosNucifera: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCocosNucifera)
#else
        .init()
#endif
    }

    /// The "photo-codiaeum-variegatum" asset catalog image.
    static var photoCodiaeumVariegatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCodiaeumVariegatum)
#else
        .init()
#endif
    }

    /// The "photo-colocasia-esculenta" asset catalog image.
    static var photoColocasiaEsculenta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoColocasiaEsculenta)
#else
        .init()
#endif
    }

    /// The "photo-cordyline" asset catalog image.
    static var photoCordyline: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCordyline)
#else
        .init()
#endif
    }

    /// The "photo-coriandrum-sativum" asset catalog image.
    static var photoCoriandrumSativum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCoriandrumSativum)
#else
        .init()
#endif
    }

    /// The "photo-cortaderia-selloana" asset catalog image.
    static var photoCortaderiaSelloana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCortaderiaSelloana)
#else
        .init()
#endif
    }

    /// The "photo-cosmos-bipinnatus" asset catalog image.
    static var photoCosmosBipinnatus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCosmosBipinnatus)
#else
        .init()
#endif
    }

    /// The "photo-cosmos-sulphureus" asset catalog image.
    static var photoCosmosSulphureus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCosmosSulphureus)
#else
        .init()
#endif
    }

    /// The "photo-crassula-ovata" asset catalog image.
    static var photoCrassulaOvata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCrassulaOvata)
#else
        .init()
#endif
    }

    /// The "photo-crassulaceae-mix" asset catalog image.
    static var photoCrassulaceaeMix: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCrassulaceaeMix)
#else
        .init()
#endif
    }

    /// The "photo-creeping-fig" asset catalog image.
    static var photoCreepingFig: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCreepingFig)
#else
        .init()
#endif
    }

    /// The "photo-crossandra-infundibuliformis" asset catalog image.
    static var photoCrossandraInfundibuliformis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCrossandraInfundibuliformis)
#else
        .init()
#endif
    }

    /// The "photo-cucumis-sativus" asset catalog image.
    static var photoCucumisSativus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCucumisSativus)
#else
        .init()
#endif
    }

    /// The "photo-cucurbita-maxima" asset catalog image.
    static var photoCucurbitaMaxima: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCucurbitaMaxima)
#else
        .init()
#endif
    }

    /// The "photo-cucurbita-moschata" asset catalog image.
    static var photoCucurbitaMoschata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCucurbitaMoschata)
#else
        .init()
#endif
    }

    /// The "photo-cucurbita-pepo" asset catalog image.
    static var photoCucurbitaPepo: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCucurbitaPepo)
#else
        .init()
#endif
    }

    /// The "photo-cupressus-macrocarpa" asset catalog image.
    static var photoCupressusMacrocarpa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCupressusMacrocarpa)
#else
        .init()
#endif
    }

    /// The "photo-cupressus-sempervirens" asset catalog image.
    static var photoCupressusSempervirens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCupressusSempervirens)
#else
        .init()
#endif
    }

    /// The "photo-curcuma-longa" asset catalog image.
    static var photoCurcumaLonga: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCurcumaLonga)
#else
        .init()
#endif
    }

    /// The "photo-curio-rowleyanus" asset catalog image.
    static var photoCurioRowleyanus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCurioRowleyanus)
#else
        .init()
#endif
    }

    /// The "photo-cycas-circinalis" asset catalog image.
    static var photoCycasCircinalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCycasCircinalis)
#else
        .init()
#endif
    }

    /// The "photo-cycas-revoluta" asset catalog image.
    static var photoCycasRevoluta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCycasRevoluta)
#else
        .init()
#endif
    }

    /// The "photo-cyclamen" asset catalog image.
    static var photoCyclamen: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCyclamen)
#else
        .init()
#endif
    }

    /// The "photo-cymbidium-ensifolium" asset catalog image.
    static var photoCymbidiumEnsifolium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCymbidiumEnsifolium)
#else
        .init()
#endif
    }

    /// The "photo-cymbopogon-citratus" asset catalog image.
    static var photoCymbopogonCitratus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCymbopogonCitratus)
#else
        .init()
#endif
    }

    /// The "photo-cymbopogon-nardus" asset catalog image.
    static var photoCymbopogonNardus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCymbopogonNardus)
#else
        .init()
#endif
    }

    /// The "photo-cynodon-dactylon" asset catalog image.
    static var photoCynodonDactylon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCynodonDactylon)
#else
        .init()
#endif
    }

    /// The "photo-cyperus-papyrus" asset catalog image.
    static var photoCyperusPapyrus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoCyperusPapyrus)
#else
        .init()
#endif
    }

    /// The "photo-dahlia-coccinea" asset catalog image.
    static var photoDahliaCoccinea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDahliaCoccinea)
#else
        .init()
#endif
    }

    /// The "photo-dahlia-imperialis" asset catalog image.
    static var photoDahliaImperialis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDahliaImperialis)
#else
        .init()
#endif
    }

    /// The "photo-dahlia-pinnata" asset catalog image.
    static var photoDahliaPinnata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDahliaPinnata)
#else
        .init()
#endif
    }

    /// The "photo-daucus-carota" asset catalog image.
    static var photoDaucusCarota: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDaucusCarota)
#else
        .init()
#endif
    }

    /// The "photo-delonix-regia" asset catalog image.
    static var photoDelonixRegia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDelonixRegia)
#else
        .init()
#endif
    }

    /// The "photo-delphinium-elatum" asset catalog image.
    static var photoDelphiniumElatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDelphiniumElatum)
#else
        .init()
#endif
    }

    /// The "photo-dendrobium-nobile" asset catalog image.
    static var photoDendrobiumNobile: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDendrobiumNobile)
#else
        .init()
#endif
    }

    /// The "photo-dendrocalamus-strictus" asset catalog image.
    static var photoDendrocalamusStrictus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDendrocalamusStrictus)
#else
        .init()
#endif
    }

    /// The "photo-dianthus-barbatus" asset catalog image.
    static var photoDianthusBarbatus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDianthusBarbatus)
#else
        .init()
#endif
    }

    /// The "photo-dianthus-caryophyllus" asset catalog image.
    static var photoDianthusCaryophyllus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDianthusCaryophyllus)
#else
        .init()
#endif
    }

    /// The "photo-dianthus-chinensis" asset catalog image.
    static var photoDianthusChinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDianthusChinensis)
#else
        .init()
#endif
    }

    /// The "photo-dieffenbachia-amoena" asset catalog image.
    static var photoDieffenbachiaAmoena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDieffenbachiaAmoena)
#else
        .init()
#endif
    }

    /// The "photo-dieffenbachia-seguine" asset catalog image.
    static var photoDieffenbachiaSeguine: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDieffenbachiaSeguine)
#else
        .init()
#endif
    }

    /// The "photo-digitalis-purpurea" asset catalog image.
    static var photoDigitalisPurpurea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDigitalisPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-dionaea-muscipula" asset catalog image.
    static var photoDionaeaMuscipula: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDionaeaMuscipula)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-angolensis" asset catalog image.
    static var photoDracaenaAngolensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaAngolensis)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-deremensis" asset catalog image.
    static var photoDracaenaDeremensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaDeremensis)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-draco" asset catalog image.
    static var photoDracaenaDraco: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaDraco)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-fragrans" asset catalog image.
    static var photoDracaenaFragrans: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaFragrans)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-marginata" asset catalog image.
    static var photoDracaenaMarginata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaMarginata)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-reflexa" asset catalog image.
    static var photoDracaenaReflexa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaReflexa)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-sanderiana" asset catalog image.
    static var photoDracaenaSanderiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaSanderiana)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-trifasciata" asset catalog image.
    static var photoDracaenaTrifasciata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDracaenaTrifasciata)
#else
        .init()
#endif
    }

    /// The "photo-drosera-capensis" asset catalog image.
    static var photoDroseraCapensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDroseraCapensis)
#else
        .init()
#endif
    }

    /// The "photo-drosera-rotundifolia" asset catalog image.
    static var photoDroseraRotundifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDroseraRotundifolia)
#else
        .init()
#endif
    }

    /// The "photo-duranta" asset catalog image.
    static var photoDuranta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDuranta)
#else
        .init()
#endif
    }

    /// The "photo-dypsis-lutescens" asset catalog image.
    static var photoDypsisLutescens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoDypsisLutescens)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-agavoides" asset catalog image.
    static var photoEcheveriaAgavoides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEcheveriaAgavoides)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-elegans" asset catalog image.
    static var photoEcheveriaElegans: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEcheveriaElegans)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-pulvinata" asset catalog image.
    static var photoEcheveriaPulvinata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEcheveriaPulvinata)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-secunda" asset catalog image.
    static var photoEcheveriaSecunda: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEcheveriaSecunda)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-setosa" asset catalog image.
    static var photoEcheveriaSetosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEcheveriaSetosa)
#else
        .init()
#endif
    }

    /// The "photo-echinacea-angustifolia" asset catalog image.
    static var photoEchinaceaAngustifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEchinaceaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-echinacea-pallida" asset catalog image.
    static var photoEchinaceaPallida: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEchinaceaPallida)
#else
        .init()
#endif
    }

    /// The "photo-echinacea-purpurea" asset catalog image.
    static var photoEchinaceaPurpurea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEchinaceaPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-echinocactus-grusonii" asset catalog image.
    static var photoEchinocactusGrusonii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEchinocactusGrusonii)
#else
        .init()
#endif
    }

    /// The "photo-epipremnum-aureum" asset catalog image.
    static var photoEpipremnumAureum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoEpipremnumAureum)
#else
        .init()
#endif
    }

    /// The "photo-eruca-vesicaria" asset catalog image.
    static var photoErucaVesicaria: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoErucaVesicaria)
#else
        .init()
#endif
    }

    /// The "photo-fargesia-murielae" asset catalog image.
    static var photoFargesiaMurielae: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFargesiaMurielae)
#else
        .init()
#endif
    }

    /// The "photo-fennel" asset catalog image.
    static var photoFennel: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFennel)
#else
        .init()
#endif
    }

    /// The "photo-ferocactus-cylindraceus" asset catalog image.
    static var photoFerocactusCylindraceus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFerocactusCylindraceus)
#else
        .init()
#endif
    }

    /// The "photo-ferocactus-wislizeni" asset catalog image.
    static var photoFerocactusWislizeni: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFerocactusWislizeni)
#else
        .init()
#endif
    }

    /// The "photo-ficus-benghalensis" asset catalog image.
    static var photoFicusBenghalensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFicusBenghalensis)
#else
        .init()
#endif
    }

    /// The "photo-ficus-benjamina" asset catalog image.
    static var photoFicusBenjamina: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFicusBenjamina)
#else
        .init()
#endif
    }

    /// The "photo-ficus-carica" asset catalog image.
    static var photoFicusCarica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFicusCarica)
#else
        .init()
#endif
    }

    /// The "photo-ficus-elastica" asset catalog image.
    static var photoFicusElastica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFicusElastica)
#else
        .init()
#endif
    }

    /// The "photo-ficus-lyrata" asset catalog image.
    static var photoFicusLyrata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFicusLyrata)
#else
        .init()
#endif
    }

    /// The "photo-ficus-microcarpa" asset catalog image.
    static var photoFicusMicrocarpa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFicusMicrocarpa)
#else
        .init()
#endif
    }

    /// The "photo-ficus-religiosa" asset catalog image.
    static var photoFicusReligiosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFicusReligiosa)
#else
        .init()
#endif
    }

    /// The "photo-fittonia-albivenis" asset catalog image.
    static var photoFittoniaAlbivenis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFittoniaAlbivenis)
#else
        .init()
#endif
    }

    /// The "photo-fittonia-verschaffeltii" asset catalog image.
    static var photoFittoniaVerschaffeltii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFittoniaVerschaffeltii)
#else
        .init()
#endif
    }

    /// The "photo-foeniculum-vulgare" asset catalog image.
    static var photoFoeniculumVulgare: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFoeniculumVulgare)
#else
        .init()
#endif
    }

    /// The "photo-fragaria" asset catalog image.
    static var photoFragaria: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFragaria)
#else
        .init()
#endif
    }

    /// The "photo-fragaria-ananassa" asset catalog image.
    static var photoFragariaAnanassa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFragariaAnanassa)
#else
        .init()
#endif
    }

    /// The "photo-fragaria-vesca" asset catalog image.
    static var photoFragariaVesca: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFragariaVesca)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia" asset catalog image.
    static var photoFuchsia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFuchsia)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia-excorticata" asset catalog image.
    static var photoFuchsiaExcorticata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFuchsiaExcorticata)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia-magellanica" asset catalog image.
    static var photoFuchsiaMagellanica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFuchsiaMagellanica)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia-triphylla" asset catalog image.
    static var photoFuchsiaTriphylla: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoFuchsiaTriphylla)
#else
        .init()
#endif
    }

    /// The "photo-gaillardia-pulchella" asset catalog image.
    static var photoGaillardiaPulchella: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGaillardiaPulchella)
#else
        .init()
#endif
    }

    /// The "photo-gardenia-jasminoides" asset catalog image.
    static var photoGardeniaJasminoides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGardeniaJasminoides)
#else
        .init()
#endif
    }

    /// The "photo-gerbera-jamesonii" asset catalog image.
    static var photoGerberaJamesonii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGerberaJamesonii)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-communis" asset catalog image.
    static var photoGladiolusCommunis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGladiolusCommunis)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-dalenii" asset catalog image.
    static var photoGladiolusDalenii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGladiolusDalenii)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-hybridus" asset catalog image.
    static var photoGladiolusHybridus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGladiolusHybridus)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-italicus" asset catalog image.
    static var photoGladiolusItalicus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGladiolusItalicus)
#else
        .init()
#endif
    }

    /// The "photo-glebionis-coronaria" asset catalog image.
    static var photoGlebionisCoronaria: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGlebionisCoronaria)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-insignis" asset catalog image.
    static var photoGoeppertiaInsignis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGoeppertiaInsignis)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-makoyana" asset catalog image.
    static var photoGoeppertiaMakoyana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGoeppertiaMakoyana)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-orbifolia" asset catalog image.
    static var photoGoeppertiaOrbifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGoeppertiaOrbifolia)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-warszewiczii" asset catalog image.
    static var photoGoeppertiaWarszewiczii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGoeppertiaWarszewiczii)
#else
        .init()
#endif
    }

    /// The "photo-gomphrena" asset catalog image.
    static var photoGomphrena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGomphrena)
#else
        .init()
#endif
    }

    /// The "photo-guzmania-lingulata" asset catalog image.
    static var photoGuzmaniaLingulata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoGuzmaniaLingulata)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-attenuata" asset catalog image.
    static var photoHaworthiaAttenuata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHaworthiaAttenuata)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-cooperi" asset catalog image.
    static var photoHaworthiaCooperi: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHaworthiaCooperi)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-fasciata" asset catalog image.
    static var photoHaworthiaFasciata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHaworthiaFasciata)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-limifolia" asset catalog image.
    static var photoHaworthiaLimifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHaworthiaLimifolia)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-retusa" asset catalog image.
    static var photoHaworthiaRetusa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHaworthiaRetusa)
#else
        .init()
#endif
    }

    /// The "photo-haworthiopsis-attenuata" asset catalog image.
    static var photoHaworthiopsisAttenuata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHaworthiopsisAttenuata)
#else
        .init()
#endif
    }

    /// The "photo-hedera-helix" asset catalog image.
    static var photoHederaHelix: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHederaHelix)
#else
        .init()
#endif
    }

    /// The "photo-helianthus-annuus" asset catalog image.
    static var photoHelianthusAnnuus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHelianthusAnnuus)
#else
        .init()
#endif
    }

    /// The "photo-heliconia-bihai" asset catalog image.
    static var photoHeliconiaBihai: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHeliconiaBihai)
#else
        .init()
#endif
    }

    /// The "photo-heliconia-psittacorum" asset catalog image.
    static var photoHeliconiaPsittacorum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHeliconiaPsittacorum)
#else
        .init()
#endif
    }

    /// The "photo-heliconia-rostrata" asset catalog image.
    static var photoHeliconiaRostrata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHeliconiaRostrata)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-mutabilis" asset catalog image.
    static var photoHibiscusMutabilis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHibiscusMutabilis)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-rosa-sinensis" asset catalog image.
    static var photoHibiscusRosaSinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHibiscusRosaSinensis)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-sabdariffa" asset catalog image.
    static var photoHibiscusSabdariffa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHibiscusSabdariffa)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-syriacus" asset catalog image.
    static var photoHibiscusSyriacus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHibiscusSyriacus)
#else
        .init()
#endif
    }

    /// The "photo-homalomena" asset catalog image.
    static var photoHomalomena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHomalomena)
#else
        .init()
#endif
    }

    /// The "photo-hosta-plantaginea" asset catalog image.
    static var photoHostaPlantaginea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHostaPlantaginea)
#else
        .init()
#endif
    }

    /// The "photo-hosta-sieboldiana" asset catalog image.
    static var photoHostaSieboldiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHostaSieboldiana)
#else
        .init()
#endif
    }

    /// The "photo-hosta-ventricosa" asset catalog image.
    static var photoHostaVentricosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHostaVentricosa)
#else
        .init()
#endif
    }

    /// The "photo-howea-forsteriana" asset catalog image.
    static var photoHoweaForsteriana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHoweaForsteriana)
#else
        .init()
#endif
    }

    /// The "photo-hoya-australis" asset catalog image.
    static var photoHoyaAustralis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHoyaAustralis)
#else
        .init()
#endif
    }

    /// The "photo-hoya-carnosa" asset catalog image.
    static var photoHoyaCarnosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHoyaCarnosa)
#else
        .init()
#endif
    }

    /// The "photo-hoya-kerrii" asset catalog image.
    static var photoHoyaKerrii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHoyaKerrii)
#else
        .init()
#endif
    }

    /// The "photo-hoya-pubicalyx" asset catalog image.
    static var photoHoyaPubicalyx: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHoyaPubicalyx)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea" asset catalog image.
    static var photoHydrangea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHydrangea)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-arborescens" asset catalog image.
    static var photoHydrangeaArborescens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHydrangeaArborescens)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-macrophylla" asset catalog image.
    static var photoHydrangeaMacrophylla: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHydrangeaMacrophylla)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-paniculata" asset catalog image.
    static var photoHydrangeaPaniculata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHydrangeaPaniculata)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-quercifolia" asset catalog image.
    static var photoHydrangeaQuercifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHydrangeaQuercifolia)
#else
        .init()
#endif
    }

    /// The "photo-hylotelephium-spectabile" asset catalog image.
    static var photoHylotelephiumSpectabile: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHylotelephiumSpectabile)
#else
        .init()
#endif
    }

    /// The "photo-hypoestes-phyllostachya" asset catalog image.
    static var photoHypoestesPhyllostachya: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoHypoestesPhyllostachya)
#else
        .init()
#endif
    }

    /// The "photo-impatiens-balsamina" asset catalog image.
    static var photoImpatiensBalsamina: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoImpatiensBalsamina)
#else
        .init()
#endif
    }

    /// The "photo-impatiens-hawkeri" asset catalog image.
    static var photoImpatiensHawkeri: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoImpatiensHawkeri)
#else
        .init()
#endif
    }

    /// The "photo-impatiens-walleriana" asset catalog image.
    static var photoImpatiensWalleriana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoImpatiensWalleriana)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-batatas" asset catalog image.
    static var photoIpomoeaBatatas: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIpomoeaBatatas)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-indica" asset catalog image.
    static var photoIpomoeaIndica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIpomoeaIndica)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-nil" asset catalog image.
    static var photoIpomoeaNil: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIpomoeaNil)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-purpurea" asset catalog image.
    static var photoIpomoeaPurpurea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIpomoeaPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-tricolor" asset catalog image.
    static var photoIpomoeaTricolor: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIpomoeaTricolor)
#else
        .init()
#endif
    }

    /// The "photo-iris-ensata" asset catalog image.
    static var photoIrisEnsata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIrisEnsata)
#else
        .init()
#endif
    }

    /// The "photo-iris-germanica" asset catalog image.
    static var photoIrisGermanica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIrisGermanica)
#else
        .init()
#endif
    }

    /// The "photo-iris-pseudacorus" asset catalog image.
    static var photoIrisPseudacorus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIrisPseudacorus)
#else
        .init()
#endif
    }

    /// The "photo-iris-reticulata" asset catalog image.
    static var photoIrisReticulata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIrisReticulata)
#else
        .init()
#endif
    }

    /// The "photo-iris-sibirica" asset catalog image.
    static var photoIrisSibirica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIrisSibirica)
#else
        .init()
#endif
    }

    /// The "photo-ixora-coccinea" asset catalog image.
    static var photoIxoraCoccinea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoIxoraCoccinea)
#else
        .init()
#endif
    }

    /// The "photo-jacaranda-mimosifolia" asset catalog image.
    static var photoJacarandaMimosifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJacarandaMimosifolia)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-grandiflorum" asset catalog image.
    static var photoJasminumGrandiflorum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJasminumGrandiflorum)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-multiflorum" asset catalog image.
    static var photoJasminumMultiflorum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJasminumMultiflorum)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-officinale" asset catalog image.
    static var photoJasminumOfficinale: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJasminumOfficinale)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-polyanthum" asset catalog image.
    static var photoJasminumPolyanthum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJasminumPolyanthum)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-sambac" asset catalog image.
    static var photoJasminumSambac: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJasminumSambac)
#else
        .init()
#endif
    }

    /// The "photo-juniperus-chinensis" asset catalog image.
    static var photoJuniperusChinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJuniperusChinensis)
#else
        .init()
#endif
    }

    /// The "photo-juniperus-procumbens" asset catalog image.
    static var photoJuniperusProcumbens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoJuniperusProcumbens)
#else
        .init()
#endif
    }

    /// The "photo-kalanchoe" asset catalog image.
    static var photoKalanchoe: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoKalanchoe)
#else
        .init()
#endif
    }

    /// The "photo-lactuca-sativa" asset catalog image.
    static var photoLactucaSativa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLactucaSativa)
#else
        .init()
#endif
    }

    /// The "photo-lagenaria-siceraria" asset catalog image.
    static var photoLagenariaSiceraria: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLagenariaSiceraria)
#else
        .init()
#endif
    }

    /// The "photo-lagerstroemia-indica" asset catalog image.
    static var photoLagerstroemiaIndica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLagerstroemiaIndica)
#else
        .init()
#endif
    }

    /// The "photo-lagerstroemia-speciosa" asset catalog image.
    static var photoLagerstroemiaSpeciosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLagerstroemiaSpeciosa)
#else
        .init()
#endif
    }

    /// The "photo-lantana-camara" asset catalog image.
    static var photoLantanaCamara: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLantanaCamara)
#else
        .init()
#endif
    }

    /// The "photo-lathyrus-odoratus" asset catalog image.
    static var photoLathyrusOdoratus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLathyrusOdoratus)
#else
        .init()
#endif
    }

    /// The "photo-laurus-nobilis" asset catalog image.
    static var photoLaurusNobilis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLaurusNobilis)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-angustifolia" asset catalog image.
    static var photoLavandulaAngustifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLavandulaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-dentata" asset catalog image.
    static var photoLavandulaDentata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLavandulaDentata)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-latifolia" asset catalog image.
    static var photoLavandulaLatifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLavandulaLatifolia)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-stoechas" asset catalog image.
    static var photoLavandulaStoechas: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLavandulaStoechas)
#else
        .init()
#endif
    }

    /// The "photo-lawsonia-inermis" asset catalog image.
    static var photoLawsoniaInermis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLawsoniaInermis)
#else
        .init()
#endif
    }

    /// The "photo-lemon-verbena" asset catalog image.
    static var photoLemonVerbena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLemonVerbena)
#else
        .init()
#endif
    }

    /// The "photo-lettuce" asset catalog image.
    static var photoLettuce: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLettuce)
#else
        .init()
#endif
    }

    /// The "photo-ligustrum-lucidum" asset catalog image.
    static var photoLigustrumLucidum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLigustrumLucidum)
#else
        .init()
#endif
    }

    /// The "photo-ligustrum-ovalifolium" asset catalog image.
    static var photoLigustrumOvalifolium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLigustrumOvalifolium)
#else
        .init()
#endif
    }

    /// The "photo-ligustrum-vulgare" asset catalog image.
    static var photoLigustrumVulgare: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLigustrumVulgare)
#else
        .init()
#endif
    }

    /// The "photo-lilium-bulbiferum" asset catalog image.
    static var photoLiliumBulbiferum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLiliumBulbiferum)
#else
        .init()
#endif
    }

    /// The "photo-lilium-candidum" asset catalog image.
    static var photoLiliumCandidum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLiliumCandidum)
#else
        .init()
#endif
    }

    /// The "photo-lilium-hybrid" asset catalog image.
    static var photoLiliumHybrid: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLiliumHybrid)
#else
        .init()
#endif
    }

    /// The "photo-lilium-lancifolium" asset catalog image.
    static var photoLiliumLancifolium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLiliumLancifolium)
#else
        .init()
#endif
    }

    /// The "photo-lilium-longiflorum" asset catalog image.
    static var photoLiliumLongiflorum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLiliumLongiflorum)
#else
        .init()
#endif
    }

    /// The "photo-lilium-regale" asset catalog image.
    static var photoLiliumRegale: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLiliumRegale)
#else
        .init()
#endif
    }

    /// The "photo-lily" asset catalog image.
    static var photoLily: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLily)
#else
        .init()
#endif
    }

    /// The "photo-lipstick-plant" asset catalog image.
    static var photoLipstickPlant: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLipstickPlant)
#else
        .init()
#endif
    }

    /// The "photo-litchi-chinensis" asset catalog image.
    static var photoLitchiChinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLitchiChinensis)
#else
        .init()
#endif
    }

    /// The "photo-lithops-aucampiae" asset catalog image.
    static var photoLithopsAucampiae: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLithopsAucampiae)
#else
        .init()
#endif
    }

    /// The "photo-luffa-acutangula" asset catalog image.
    static var photoLuffaAcutangula: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLuffaAcutangula)
#else
        .init()
#endif
    }

    /// The "photo-luffa-aegyptiaca" asset catalog image.
    static var photoLuffaAegyptiaca: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLuffaAegyptiaca)
#else
        .init()
#endif
    }

    /// The "photo-lupinus-polyphyllus" asset catalog image.
    static var photoLupinusPolyphyllus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoLupinusPolyphyllus)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-grandiflora" asset catalog image.
    static var photoMagnoliaGrandiflora: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMagnoliaGrandiflora)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-liliiflora" asset catalog image.
    static var photoMagnoliaLiliiflora: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMagnoliaLiliiflora)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-soulangeana" asset catalog image.
    static var photoMagnoliaSoulangeana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMagnoliaSoulangeana)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-stellata" asset catalog image.
    static var photoMagnoliaStellata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMagnoliaStellata)
#else
        .init()
#endif
    }

    /// The "photo-majesty-palm" asset catalog image.
    static var photoMajestyPalm: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMajestyPalm)
#else
        .init()
#endif
    }

    /// The "photo-malus-domestica" asset catalog image.
    static var photoMalusDomestica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMalusDomestica)
#else
        .init()
#endif
    }

    /// The "photo-mangifera-indica" asset catalog image.
    static var photoMangiferaIndica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMangiferaIndica)
#else
        .init()
#endif
    }

    /// The "photo-manilkara-zapota" asset catalog image.
    static var photoManilkaraZapota: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoManilkaraZapota)
#else
        .init()
#endif
    }

    /// The "photo-maranta-arundinacea" asset catalog image.
    static var photoMarantaArundinacea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMarantaArundinacea)
#else
        .init()
#endif
    }

    /// The "photo-maranta-leuconeura" asset catalog image.
    static var photoMarantaLeuconeura: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMarantaLeuconeura)
#else
        .init()
#endif
    }

    /// The "photo-marjoram" asset catalog image.
    static var photoMarjoram: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMarjoram)
#else
        .init()
#endif
    }

    /// The "photo-matricaria-chamomilla" asset catalog image.
    static var photoMatricariaChamomilla: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMatricariaChamomilla)
#else
        .init()
#endif
    }

    /// The "photo-melissa-officinalis" asset catalog image.
    static var photoMelissaOfficinalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMelissaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-mentha" asset catalog image.
    static var photoMentha: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMentha)
#else
        .init()
#endif
    }

    /// The "photo-mentha-arvensis" asset catalog image.
    static var photoMenthaArvensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMenthaArvensis)
#else
        .init()
#endif
    }

    /// The "photo-mentha-piperita" asset catalog image.
    static var photoMenthaPiperita: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMenthaPiperita)
#else
        .init()
#endif
    }

    /// The "photo-mentha-pulegium" asset catalog image.
    static var photoMenthaPulegium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMenthaPulegium)
#else
        .init()
#endif
    }

    /// The "photo-mentha-spicata" asset catalog image.
    static var photoMenthaSpicata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMenthaSpicata)
#else
        .init()
#endif
    }

    /// The "photo-meyer-lemon" asset catalog image.
    static var photoMeyerLemon: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMeyerLemon)
#else
        .init()
#endif
    }

    /// The "photo-mimosa-pudica" asset catalog image.
    static var photoMimosaPudica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMimosaPudica)
#else
        .init()
#endif
    }

    /// The "photo-momordica-charantia" asset catalog image.
    static var photoMomordicaCharantia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMomordicaCharantia)
#else
        .init()
#endif
    }

    /// The "photo-monstera-adansonii" asset catalog image.
    static var photoMonsteraAdansonii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMonsteraAdansonii)
#else
        .init()
#endif
    }

    /// The "photo-monstera-deliciosa" asset catalog image.
    static var photoMonsteraDeliciosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMonsteraDeliciosa)
#else
        .init()
#endif
    }

    /// The "photo-monstera-dubia" asset catalog image.
    static var photoMonsteraDubia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMonsteraDubia)
#else
        .init()
#endif
    }

    /// The "photo-monstera-obliqua" asset catalog image.
    static var photoMonsteraObliqua: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMonsteraObliqua)
#else
        .init()
#endif
    }

    /// The "photo-moringa-oleifera" asset catalog image.
    static var photoMoringaOleifera: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMoringaOleifera)
#else
        .init()
#endif
    }

    /// The "photo-morus-alba" asset catalog image.
    static var photoMorusAlba: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMorusAlba)
#else
        .init()
#endif
    }

    /// The "photo-morus-nigra" asset catalog image.
    static var photoMorusNigra: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMorusNigra)
#else
        .init()
#endif
    }

    /// The "photo-morus-rubra" asset catalog image.
    static var photoMorusRubra: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMorusRubra)
#else
        .init()
#endif
    }

    /// The "photo-murraya-koenigii" asset catalog image.
    static var photoMurrayaKoenigii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMurrayaKoenigii)
#else
        .init()
#endif
    }

    /// The "photo-musa-acuminata" asset catalog image.
    static var photoMusaAcuminata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMusaAcuminata)
#else
        .init()
#endif
    }

    /// The "photo-musa-balbisiana" asset catalog image.
    static var photoMusaBalbisiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMusaBalbisiana)
#else
        .init()
#endif
    }

    /// The "photo-musa-paradisiaca" asset catalog image.
    static var photoMusaParadisiaca: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoMusaParadisiaca)
#else
        .init()
#endif
    }

    /// The "photo-narcissus-poeticus" asset catalog image.
    static var photoNarcissusPoeticus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNarcissusPoeticus)
#else
        .init()
#endif
    }

    /// The "photo-narcissus-pseudonarcissus" asset catalog image.
    static var photoNarcissusPseudonarcissus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNarcissusPseudonarcissus)
#else
        .init()
#endif
    }

    /// The "photo-narcissus-tazetta" asset catalog image.
    static var photoNarcissusTazetta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNarcissusTazetta)
#else
        .init()
#endif
    }

    /// The "photo-nelumbo-nucifera" asset catalog image.
    static var photoNelumboNucifera: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNelumboNucifera)
#else
        .init()
#endif
    }

    /// The "photo-neoregelia-carolinae" asset catalog image.
    static var photoNeoregeliaCarolinae: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNeoregeliaCarolinae)
#else
        .init()
#endif
    }

    /// The "photo-nepenthes-alata" asset catalog image.
    static var photoNepenthesAlata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNepenthesAlata)
#else
        .init()
#endif
    }

    /// The "photo-nepenthes-rajah" asset catalog image.
    static var photoNepenthesRajah: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNepenthesRajah)
#else
        .init()
#endif
    }

    /// The "photo-nepeta-cataria" asset catalog image.
    static var photoNepetaCataria: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNepetaCataria)
#else
        .init()
#endif
    }

    /// The "photo-nephrolepis-exaltata" asset catalog image.
    static var photoNephrolepisExaltata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNephrolepisExaltata)
#else
        .init()
#endif
    }

    /// The "photo-nerium-oleander" asset catalog image.
    static var photoNeriumOleander: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNeriumOleander)
#else
        .init()
#endif
    }

    /// The "photo-nerve-plant" asset catalog image.
    static var photoNervePlant: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNervePlant)
#else
        .init()
#endif
    }

    /// The "photo-nyctanthes-arbor-tristis" asset catalog image.
    static var photoNyctanthesArborTristis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNyctanthesArborTristis)
#else
        .init()
#endif
    }

    /// The "photo-nymphaea-alba" asset catalog image.
    static var photoNymphaeaAlba: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNymphaeaAlba)
#else
        .init()
#endif
    }

    /// The "photo-nymphaea-caerulea" asset catalog image.
    static var photoNymphaeaCaerulea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNymphaeaCaerulea)
#else
        .init()
#endif
    }

    /// The "photo-nymphaea-nouchali" asset catalog image.
    static var photoNymphaeaNouchali: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoNymphaeaNouchali)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-americanum" asset catalog image.
    static var photoOcimumAmericanum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOcimumAmericanum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-basilicum" asset catalog image.
    static var photoOcimumBasilicum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOcimumBasilicum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-gratissimum" asset catalog image.
    static var photoOcimumGratissimum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOcimumGratissimum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-sanctum" asset catalog image.
    static var photoOcimumSanctum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOcimumSanctum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-tenuiflorum" asset catalog image.
    static var photoOcimumTenuiflorum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOcimumTenuiflorum)
#else
        .init()
#endif
    }

    /// The "photo-olea-europaea" asset catalog image.
    static var photoOleaEuropaea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOleaEuropaea)
#else
        .init()
#endif
    }

    /// The "photo-onion" asset catalog image.
    static var photoOnion: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOnion)
#else
        .init()
#endif
    }

    /// The "photo-opuntia-ficus-indica" asset catalog image.
    static var photoOpuntiaFicusIndica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOpuntiaFicusIndica)
#else
        .init()
#endif
    }

    /// The "photo-opuntia-microdasys" asset catalog image.
    static var photoOpuntiaMicrodasys: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOpuntiaMicrodasys)
#else
        .init()
#endif
    }

    /// The "photo-orchid" asset catalog image.
    static var photoOrchid: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOrchid)
#else
        .init()
#endif
    }

    /// The "photo-origanum-majorana" asset catalog image.
    static var photoOriganumMajorana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOriganumMajorana)
#else
        .init()
#endif
    }

    /// The "photo-origanum-vulgare" asset catalog image.
    static var photoOriganumVulgare: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOriganumVulgare)
#else
        .init()
#endif
    }

    /// The "photo-ornamental-grass" asset catalog image.
    static var photoOrnamentalGrass: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOrnamentalGrass)
#else
        .init()
#endif
    }

    /// The "photo-osteospermum-ecklonis" asset catalog image.
    static var photoOsteospermumEcklonis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOsteospermumEcklonis)
#else
        .init()
#endif
    }

    /// The "photo-oxalis-triangularis" asset catalog image.
    static var photoOxalisTriangularis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoOxalisTriangularis)
#else
        .init()
#endif
    }

    /// The "photo-paeonia-lactiflora" asset catalog image.
    static var photoPaeoniaLactiflora: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPaeoniaLactiflora)
#else
        .init()
#endif
    }

    /// The "photo-paeonia-officinalis" asset catalog image.
    static var photoPaeoniaOfficinalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPaeoniaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-paeonia-suffruticosa" asset catalog image.
    static var photoPaeoniaSuffruticosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPaeoniaSuffruticosa)
#else
        .init()
#endif
    }

    /// The "photo-pandanus-amaryllifolius" asset catalog image.
    static var photoPandanusAmaryllifolius: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPandanusAmaryllifolius)
#else
        .init()
#endif
    }

    /// The "photo-passiflora-edulis" asset catalog image.
    static var photoPassifloraEdulis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPassifloraEdulis)
#else
        .init()
#endif
    }

    /// The "photo-passion-flower" asset catalog image.
    static var photoPassionFlower: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPassionFlower)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium" asset catalog image.
    static var photoPelargonium: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPelargonium)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-grandiflorum" asset catalog image.
    static var photoPelargoniumGrandiflorum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPelargoniumGrandiflorum)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-graveolens" asset catalog image.
    static var photoPelargoniumGraveolens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPelargoniumGraveolens)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-peltatum" asset catalog image.
    static var photoPelargoniumPeltatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPelargoniumPeltatum)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-zonale" asset catalog image.
    static var photoPelargoniumZonale: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPelargoniumZonale)
#else
        .init()
#endif
    }

    /// The "photo-pellaea-rotundifolia" asset catalog image.
    static var photoPellaeaRotundifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPellaeaRotundifolia)
#else
        .init()
#endif
    }

    /// The "photo-pentas-lanceolata" asset catalog image.
    static var photoPentasLanceolata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPentasLanceolata)
#else
        .init()
#endif
    }

    /// The "photo-peperomia-argyreia" asset catalog image.
    static var photoPeperomiaArgyreia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPeperomiaArgyreia)
#else
        .init()
#endif
    }

    /// The "photo-peperomia-caperata" asset catalog image.
    static var photoPeperomiaCaperata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPeperomiaCaperata)
#else
        .init()
#endif
    }

    /// The "photo-peperomia-obtusifolia" asset catalog image.
    static var photoPeperomiaObtusifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPeperomiaObtusifolia)
#else
        .init()
#endif
    }

    /// The "photo-persea-americana" asset catalog image.
    static var photoPerseaAmericana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPerseaAmericana)
#else
        .init()
#endif
    }

    /// The "photo-petroselinum-crispum" asset catalog image.
    static var photoPetroselinumCrispum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPetroselinumCrispum)
#else
        .init()
#endif
    }

    /// The "photo-petunia" asset catalog image.
    static var photoPetunia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPetunia)
#else
        .init()
#endif
    }

    /// The "photo-petunia-axillaris" asset catalog image.
    static var photoPetuniaAxillaris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPetuniaAxillaris)
#else
        .init()
#endif
    }

    /// The "photo-petunia-integrifolia" asset catalog image.
    static var photoPetuniaIntegrifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPetuniaIntegrifolia)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-amabilis" asset catalog image.
    static var photoPhalaenopsisAmabilis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhalaenopsisAmabilis)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-equestris" asset catalog image.
    static var photoPhalaenopsisEquestris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhalaenopsisEquestris)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-hybrid" asset catalog image.
    static var photoPhalaenopsisHybrid: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhalaenopsisHybrid)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-schilleriana" asset catalog image.
    static var photoPhalaenopsisSchilleriana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhalaenopsisSchilleriana)
#else
        .init()
#endif
    }

    /// The "photo-phaseolus-vulgaris" asset catalog image.
    static var photoPhaseolusVulgaris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhaseolusVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-erubescens" asset catalog image.
    static var photoPhilodendronErubescens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhilodendronErubescens)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-gloriosum" asset catalog image.
    static var photoPhilodendronGloriosum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhilodendronGloriosum)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-hederaceum" asset catalog image.
    static var photoPhilodendronHederaceum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhilodendronHederaceum)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-melanochrysum" asset catalog image.
    static var photoPhilodendronMelanochrysum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhilodendronMelanochrysum)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-verrucosum" asset catalog image.
    static var photoPhilodendronVerrucosum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhilodendronVerrucosum)
#else
        .init()
#endif
    }

    /// The "photo-phyllanthus-emblica" asset catalog image.
    static var photoPhyllanthusEmblica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhyllanthusEmblica)
#else
        .init()
#endif
    }

    /// The "photo-phyllostachys-aurea" asset catalog image.
    static var photoPhyllostachysAurea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPhyllostachysAurea)
#else
        .init()
#endif
    }

    /// The "photo-pilea-peperomioides" asset catalog image.
    static var photoPileaPeperomioides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPileaPeperomioides)
#else
        .init()
#endif
    }

    /// The "photo-piper-betle" asset catalog image.
    static var photoPiperBetle: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPiperBetle)
#else
        .init()
#endif
    }

    /// The "photo-pistia-stratiotes" asset catalog image.
    static var photoPistiaStratiotes: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPistiaStratiotes)
#else
        .init()
#endif
    }

    /// The "photo-pisum-sativum" asset catalog image.
    static var photoPisumSativum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPisumSativum)
#else
        .init()
#endif
    }

    /// The "photo-plantago-major" asset catalog image.
    static var photoPlantagoMajor: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlantagoMajor)
#else
        .init()
#endif
    }

    /// The "photo-platycerium-alcicorne" asset catalog image.
    static var photoPlatyceriumAlcicorne: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlatyceriumAlcicorne)
#else
        .init()
#endif
    }

    /// The "photo-platycerium-bifurcatum" asset catalog image.
    static var photoPlatyceriumBifurcatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlatyceriumBifurcatum)
#else
        .init()
#endif
    }

    /// The "photo-platycerium-superbum" asset catalog image.
    static var photoPlatyceriumSuperbum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlatyceriumSuperbum)
#else
        .init()
#endif
    }

    /// The "photo-platycladus-orientalis" asset catalog image.
    static var photoPlatycladusOrientalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlatycladusOrientalis)
#else
        .init()
#endif
    }

    /// The "photo-plectranthus-scutellarioides" asset catalog image.
    static var photoPlectranthusScutellarioides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlectranthusScutellarioides)
#else
        .init()
#endif
    }

    /// The "photo-plumbago" asset catalog image.
    static var photoPlumbago: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlumbago)
#else
        .init()
#endif
    }

    /// The "photo-plumeria-alba" asset catalog image.
    static var photoPlumeriaAlba: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlumeriaAlba)
#else
        .init()
#endif
    }

    /// The "photo-plumeria-obtusa" asset catalog image.
    static var photoPlumeriaObtusa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlumeriaObtusa)
#else
        .init()
#endif
    }

    /// The "photo-plumeria-rubra" asset catalog image.
    static var photoPlumeriaRubra: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPlumeriaRubra)
#else
        .init()
#endif
    }

    /// The "photo-poinsettia" asset catalog image.
    static var photoPoinsettia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPoinsettia)
#else
        .init()
#endif
    }

    /// The "photo-pontederia-crassipes" asset catalog image.
    static var photoPontederiaCrassipes: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPontederiaCrassipes)
#else
        .init()
#endif
    }

    /// The "photo-portulaca-grandiflora" asset catalog image.
    static var photoPortulacaGrandiflora: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPortulacaGrandiflora)
#else
        .init()
#endif
    }

    /// The "photo-portulaca-oleracea" asset catalog image.
    static var photoPortulacaOleracea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPortulacaOleracea)
#else
        .init()
#endif
    }

    /// The "photo-portulacaria-afra" asset catalog image.
    static var photoPortulacariaAfra: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPortulacariaAfra)
#else
        .init()
#endif
    }

    /// The "photo-prunella-vulgaris" asset catalog image.
    static var photoPrunellaVulgaris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPrunellaVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-prunus-armeniaca" asset catalog image.
    static var photoPrunusArmeniaca: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPrunusArmeniaca)
#else
        .init()
#endif
    }

    /// The "photo-prunus-campanulata" asset catalog image.
    static var photoPrunusCampanulata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPrunusCampanulata)
#else
        .init()
#endif
    }

    /// The "photo-prunus-domestica" asset catalog image.
    static var photoPrunusDomestica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPrunusDomestica)
#else
        .init()
#endif
    }

    /// The "photo-prunus-persica" asset catalog image.
    static var photoPrunusPersica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPrunusPersica)
#else
        .init()
#endif
    }

    /// The "photo-prunus-serrulata" asset catalog image.
    static var photoPrunusSerrulata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPrunusSerrulata)
#else
        .init()
#endif
    }

    /// The "photo-prunus-yedoensis" asset catalog image.
    static var photoPrunusYedoensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPrunusYedoensis)
#else
        .init()
#endif
    }

    /// The "photo-psidium-guajava" asset catalog image.
    static var photoPsidiumGuajava: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPsidiumGuajava)
#else
        .init()
#endif
    }

    /// The "photo-punica-granatum" asset catalog image.
    static var photoPunicaGranatum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPunicaGranatum)
#else
        .init()
#endif
    }

    /// The "photo-purple-shamrock" asset catalog image.
    static var photoPurpleShamrock: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPurpleShamrock)
#else
        .init()
#endif
    }

    /// The "photo-pyrus-communis" asset catalog image.
    static var photoPyrusCommunis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoPyrusCommunis)
#else
        .init()
#endif
    }

    /// The "photo-raphanus-sativus" asset catalog image.
    static var photoRaphanusSativus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRaphanusSativus)
#else
        .init()
#endif
    }

    /// The "photo-rhaphidophora-tetrasperma" asset catalog image.
    static var photoRhaphidophoraTetrasperma: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhaphidophoraTetrasperma)
#else
        .init()
#endif
    }

    /// The "photo-rhapis-excelsa" asset catalog image.
    static var photoRhapisExcelsa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhapisExcelsa)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-arboreum" asset catalog image.
    static var photoRhododendronArboreum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhododendronArboreum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-indicum" asset catalog image.
    static var photoRhododendronIndicum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhododendronIndicum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-luteum" asset catalog image.
    static var photoRhododendronLuteum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhododendronLuteum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-molle" asset catalog image.
    static var photoRhododendronMolle: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhododendronMolle)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-ponticum" asset catalog image.
    static var photoRhododendronPonticum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhododendronPonticum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-simsii" asset catalog image.
    static var photoRhododendronSimsii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRhododendronSimsii)
#else
        .init()
#endif
    }

    /// The "photo-rosa-banksiae" asset catalog image.
    static var photoRosaBanksiae: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRosaBanksiae)
#else
        .init()
#endif
    }

    /// The "photo-rosa-canina" asset catalog image.
    static var photoRosaCanina: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRosaCanina)
#else
        .init()
#endif
    }

    /// The "photo-rosa-chinensis" asset catalog image.
    static var photoRosaChinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRosaChinensis)
#else
        .init()
#endif
    }

    /// The "photo-rosa-damascena" asset catalog image.
    static var photoRosaDamascena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRosaDamascena)
#else
        .init()
#endif
    }

    /// The "photo-rosa-gallica" asset catalog image.
    static var photoRosaGallica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRosaGallica)
#else
        .init()
#endif
    }

    /// The "photo-rosa-multiflora" asset catalog image.
    static var photoRosaMultiflora: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRosaMultiflora)
#else
        .init()
#endif
    }

    /// The "photo-rosa-rugosa" asset catalog image.
    static var photoRosaRugosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRosaRugosa)
#else
        .init()
#endif
    }

    /// The "photo-rose" asset catalog image.
    static var photoRose: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRose)
#else
        .init()
#endif
    }

    /// The "photo-rubus-fruticosus" asset catalog image.
    static var photoRubusFruticosus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRubusFruticosus)
#else
        .init()
#endif
    }

    /// The "photo-rubus-idaeus" asset catalog image.
    static var photoRubusIdaeus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRubusIdaeus)
#else
        .init()
#endif
    }

    /// The "photo-rubus-ulmifolius" asset catalog image.
    static var photoRubusUlmifolius: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRubusUlmifolius)
#else
        .init()
#endif
    }

    /// The "photo-ruellia" asset catalog image.
    static var photoRuellia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoRuellia)
#else
        .init()
#endif
    }

    /// The "photo-sago-palm" asset catalog image.
    static var photoSagoPalm: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSagoPalm)
#else
        .init()
#endif
    }

    /// The "photo-salix-babylonica" asset catalog image.
    static var photoSalixBabylonica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSalixBabylonica)
#else
        .init()
#endif
    }

    /// The "photo-salvia-farinacea" asset catalog image.
    static var photoSalviaFarinacea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSalviaFarinacea)
#else
        .init()
#endif
    }

    /// The "photo-salvia-hispanica" asset catalog image.
    static var photoSalviaHispanica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSalviaHispanica)
#else
        .init()
#endif
    }

    /// The "photo-salvia-nemorosa" asset catalog image.
    static var photoSalviaNemorosa: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSalviaNemorosa)
#else
        .init()
#endif
    }

    /// The "photo-salvia-officinalis" asset catalog image.
    static var photoSalviaOfficinalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSalviaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-salvia-rosmarinus" asset catalog image.
    static var photoSalviaRosmarinus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSalviaRosmarinus)
#else
        .init()
#endif
    }

    /// The "photo-salvia-splendens" asset catalog image.
    static var photoSalviaSplendens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSalviaSplendens)
#else
        .init()
#endif
    }

    /// The "photo-santalum-album" asset catalog image.
    static var photoSantalumAlbum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSantalumAlbum)
#else
        .init()
#endif
    }

    /// The "photo-sarracenia-purpurea" asset catalog image.
    static var photoSarraceniaPurpurea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSarraceniaPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-schefflera-arboricola" asset catalog image.
    static var photoScheffleraArboricola: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoScheffleraArboricola)
#else
        .init()
#endif
    }

    /// The "photo-schlumbergera-russelliana" asset catalog image.
    static var photoSchlumbergeraRusselliana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSchlumbergeraRusselliana)
#else
        .init()
#endif
    }

    /// The "photo-schlumbergera-truncata" asset catalog image.
    static var photoSchlumbergeraTruncata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSchlumbergeraTruncata)
#else
        .init()
#endif
    }

    /// The "photo-sedum" asset catalog image.
    static var photoSedum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSedum)
#else
        .init()
#endif
    }

    /// The "photo-sedum-acre" asset catalog image.
    static var photoSedumAcre: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSedumAcre)
#else
        .init()
#endif
    }

    /// The "photo-sedum-adolphi" asset catalog image.
    static var photoSedumAdolphi: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSedumAdolphi)
#else
        .init()
#endif
    }

    /// The "photo-sedum-album" asset catalog image.
    static var photoSedumAlbum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSedumAlbum)
#else
        .init()
#endif
    }

    /// The "photo-sedum-morganianum" asset catalog image.
    static var photoSedumMorganianum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSedumMorganianum)
#else
        .init()
#endif
    }

    /// The "photo-sedum-rubrotinctum" asset catalog image.
    static var photoSedumRubrotinctum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSedumRubrotinctum)
#else
        .init()
#endif
    }

    /// The "photo-selenicereus-costaricensis" asset catalog image.
    static var photoSelenicereusCostaricensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSelenicereusCostaricensis)
#else
        .init()
#endif
    }

    /// The "photo-selenicereus-undatus" asset catalog image.
    static var photoSelenicereusUndatus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSelenicereusUndatus)
#else
        .init()
#endif
    }

    /// The "photo-shatavari" asset catalog image.
    static var photoShatavari: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoShatavari)
#else
        .init()
#endif
    }

    /// The "photo-solanum-lycopersicum" asset catalog image.
    static var photoSolanumLycopersicum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSolanumLycopersicum)
#else
        .init()
#endif
    }

    /// The "photo-solanum-melongena" asset catalog image.
    static var photoSolanumMelongena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSolanumMelongena)
#else
        .init()
#endif
    }

    /// The "photo-solanum-tuberosum" asset catalog image.
    static var photoSolanumTuberosum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSolanumTuberosum)
#else
        .init()
#endif
    }

    /// The "photo-spathiphyllum-floribundum" asset catalog image.
    static var photoSpathiphyllumFloribundum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSpathiphyllumFloribundum)
#else
        .init()
#endif
    }

    /// The "photo-spathiphyllum-wallisii" asset catalog image.
    static var photoSpathiphyllumWallisii: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSpathiphyllumWallisii)
#else
        .init()
#endif
    }

    /// The "photo-spinacia-oleracea" asset catalog image.
    static var photoSpinaciaOleracea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSpinaciaOleracea)
#else
        .init()
#endif
    }

    /// The "photo-stevia-rebaudiana" asset catalog image.
    static var photoSteviaRebaudiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSteviaRebaudiana)
#else
        .init()
#endif
    }

    /// The "photo-strelitzia-nicolai" asset catalog image.
    static var photoStrelitziaNicolai: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoStrelitziaNicolai)
#else
        .init()
#endif
    }

    /// The "photo-strelitzia-reginae" asset catalog image.
    static var photoStrelitziaReginae: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoStrelitziaReginae)
#else
        .init()
#endif
    }

    /// The "photo-streptocarpus-ionanthus" asset catalog image.
    static var photoStreptocarpusIonanthus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoStreptocarpusIonanthus)
#else
        .init()
#endif
    }

    /// The "photo-stromanthe-sanguinea" asset catalog image.
    static var photoStromantheSanguinea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoStromantheSanguinea)
#else
        .init()
#endif
    }

    /// The "photo-succulents" asset catalog image.
    static var photoSucculents: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSucculents)
#else
        .init()
#endif
    }

    /// The "photo-sunflower" asset catalog image.
    static var photoSunflower: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSunflower)
#else
        .init()
#endif
    }

    /// The "photo-sweet-potato-vine" asset catalog image.
    static var photoSweetPotatoVine: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSweetPotatoVine)
#else
        .init()
#endif
    }

    /// The "photo-symphytum-officinale" asset catalog image.
    static var photoSymphytumOfficinale: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSymphytumOfficinale)
#else
        .init()
#endif
    }

    /// The "photo-syngonium-podophyllum" asset catalog image.
    static var photoSyngoniumPodophyllum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSyngoniumPodophyllum)
#else
        .init()
#endif
    }

    /// The "photo-syzygium-cumini" asset catalog image.
    static var photoSyzygiumCumini: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoSyzygiumCumini)
#else
        .init()
#endif
    }

    /// The "photo-tagetes-erecta" asset catalog image.
    static var photoTagetesErecta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTagetesErecta)
#else
        .init()
#endif
    }

    /// The "photo-tagetes-patula" asset catalog image.
    static var photoTagetesPatula: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTagetesPatula)
#else
        .init()
#endif
    }

    /// The "photo-tagetes-tenuifolia" asset catalog image.
    static var photoTagetesTenuifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTagetesTenuifolia)
#else
        .init()
#endif
    }

    /// The "photo-thaumatophyllum-bipinnatifidum" asset catalog image.
    static var photoThaumatophyllumBipinnatifidum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoThaumatophyllumBipinnatifidum)
#else
        .init()
#endif
    }

    /// The "photo-thuja-occidentalis" asset catalog image.
    static var photoThujaOccidentalis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoThujaOccidentalis)
#else
        .init()
#endif
    }

    /// The "photo-thuja-plicata" asset catalog image.
    static var photoThujaPlicata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoThujaPlicata)
#else
        .init()
#endif
    }

    /// The "photo-thymus-citriodorus" asset catalog image.
    static var photoThymusCitriodorus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoThymusCitriodorus)
#else
        .init()
#endif
    }

    /// The "photo-thymus-praecox" asset catalog image.
    static var photoThymusPraecox: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoThymusPraecox)
#else
        .init()
#endif
    }

    /// The "photo-thymus-vulgaris" asset catalog image.
    static var photoThymusVulgaris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoThymusVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-aeranthos" asset catalog image.
    static var photoTillandsiaAeranthos: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTillandsiaAeranthos)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-cyanea" asset catalog image.
    static var photoTillandsiaCyanea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTillandsiaCyanea)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-ionantha" asset catalog image.
    static var photoTillandsiaIonantha: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTillandsiaIonantha)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-usneoides" asset catalog image.
    static var photoTillandsiaUsneoides: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTillandsiaUsneoides)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-xerographica" asset catalog image.
    static var photoTillandsiaXerographica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTillandsiaXerographica)
#else
        .init()
#endif
    }

    /// The "photo-tinospora-cordifolia" asset catalog image.
    static var photoTinosporaCordifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTinosporaCordifolia)
#else
        .init()
#endif
    }

    /// The "photo-tomato" asset catalog image.
    static var photoTomato: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTomato)
#else
        .init()
#endif
    }

    /// The "photo-torenia" asset catalog image.
    static var photoTorenia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTorenia)
#else
        .init()
#endif
    }

    /// The "photo-trachyspermum-ammi" asset catalog image.
    static var photoTrachyspermumAmmi: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTrachyspermumAmmi)
#else
        .init()
#endif
    }

    /// The "photo-tradescantia-zebrina" asset catalog image.
    static var photoTradescantiaZebrina: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTradescantiaZebrina)
#else
        .init()
#endif
    }

    /// The "photo-trifolium-pratense" asset catalog image.
    static var photoTrifoliumPratense: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTrifoliumPratense)
#else
        .init()
#endif
    }

    /// The "photo-trifolium-repens" asset catalog image.
    static var photoTrifoliumRepens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTrifoliumRepens)
#else
        .init()
#endif
    }

    /// The "photo-trigonella-foenum-graecum" asset catalog image.
    static var photoTrigonellaFoenumGraecum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTrigonellaFoenumGraecum)
#else
        .init()
#endif
    }

    /// The "photo-tropaeolum-majus" asset catalog image.
    static var photoTropaeolumMajus: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTropaeolumMajus)
#else
        .init()
#endif
    }

    /// The "photo-tulipa-clusiana" asset catalog image.
    static var photoTulipaClusiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTulipaClusiana)
#else
        .init()
#endif
    }

    /// The "photo-tulipa-gesneriana" asset catalog image.
    static var photoTulipaGesneriana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTulipaGesneriana)
#else
        .init()
#endif
    }

    /// The "photo-tulipa-sylvestris" asset catalog image.
    static var photoTulipaSylvestris: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTulipaSylvestris)
#else
        .init()
#endif
    }

    /// The "photo-typha-angustifolia" asset catalog image.
    static var photoTyphaAngustifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTyphaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-typha-latifolia" asset catalog image.
    static var photoTyphaLatifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoTyphaLatifolia)
#else
        .init()
#endif
    }

    /// The "photo-vaccinium-corymbosum" asset catalog image.
    static var photoVacciniumCorymbosum: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVacciniumCorymbosum)
#else
        .init()
#endif
    }

    /// The "photo-vanda-coerulea" asset catalog image.
    static var photoVandaCoerulea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVandaCoerulea)
#else
        .init()
#endif
    }

    /// The "photo-verbena" asset catalog image.
    static var photoVerbena: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVerbena)
#else
        .init()
#endif
    }

    /// The "photo-vigna-radiata" asset catalog image.
    static var photoVignaRadiata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVignaRadiata)
#else
        .init()
#endif
    }

    /// The "photo-vigna-unguiculata" asset catalog image.
    static var photoVignaUnguiculata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVignaUnguiculata)
#else
        .init()
#endif
    }

    /// The "photo-vinca-major" asset catalog image.
    static var photoVincaMajor: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVincaMajor)
#else
        .init()
#endif
    }

    /// The "photo-vinca-minor" asset catalog image.
    static var photoVincaMinor: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVincaMinor)
#else
        .init()
#endif
    }

    /// The "photo-viola" asset catalog image.
    static var photoViola: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoViola)
#else
        .init()
#endif
    }

    /// The "photo-viola-cornuta" asset catalog image.
    static var photoViolaCornuta: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoViolaCornuta)
#else
        .init()
#endif
    }

    /// The "photo-viola-odorata" asset catalog image.
    static var photoViolaOdorata: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoViolaOdorata)
#else
        .init()
#endif
    }

    /// The "photo-viola-tricolor" asset catalog image.
    static var photoViolaTricolor: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoViolaTricolor)
#else
        .init()
#endif
    }

    /// The "photo-viola-wittrockiana" asset catalog image.
    static var photoViolaWittrockiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoViolaWittrockiana)
#else
        .init()
#endif
    }

    /// The "photo-vitis-vinifera" asset catalog image.
    static var photoVitisVinifera: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVitisVinifera)
#else
        .init()
#endif
    }

    /// The "photo-vriesea-splendens" asset catalog image.
    static var photoVrieseaSplendens: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoVrieseaSplendens)
#else
        .init()
#endif
    }

    /// The "photo-wheatgrass" asset catalog image.
    static var photoWheatgrass: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoWheatgrass)
#else
        .init()
#endif
    }

    /// The "photo-wisteria-floribunda" asset catalog image.
    static var photoWisteriaFloribunda: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoWisteriaFloribunda)
#else
        .init()
#endif
    }

    /// The "photo-wisteria-sinensis" asset catalog image.
    static var photoWisteriaSinensis: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoWisteriaSinensis)
#else
        .init()
#endif
    }

    /// The "photo-withania-somnifera" asset catalog image.
    static var photoWithaniaSomnifera: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoWithaniaSomnifera)
#else
        .init()
#endif
    }

    /// The "photo-yucca-elephantipes" asset catalog image.
    static var photoYuccaElephantipes: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoYuccaElephantipes)
#else
        .init()
#endif
    }

    /// The "photo-zamia-furfuracea" asset catalog image.
    static var photoZamiaFurfuracea: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZamiaFurfuracea)
#else
        .init()
#endif
    }

    /// The "photo-zamioculcas-zamiifolia" asset catalog image.
    static var photoZamioculcasZamiifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZamioculcasZamiifolia)
#else
        .init()
#endif
    }

    /// The "photo-zea-mays" asset catalog image.
    static var photoZeaMays: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZeaMays)
#else
        .init()
#endif
    }

    /// The "photo-zingiber-officinale" asset catalog image.
    static var photoZingiberOfficinale: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZingiberOfficinale)
#else
        .init()
#endif
    }

    /// The "photo-zinnia-angustifolia" asset catalog image.
    static var photoZinniaAngustifolia: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZinniaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-zinnia-elegans" asset catalog image.
    static var photoZinniaElegans: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZinniaElegans)
#else
        .init()
#endif
    }

    /// The "photo-zinnia-peruviana" asset catalog image.
    static var photoZinniaPeruviana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZinniaPeruviana)
#else
        .init()
#endif
    }

    /// The "photo-ziziphus-jujuba" asset catalog image.
    static var photoZiziphusJujuba: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZiziphusJujuba)
#else
        .init()
#endif
    }

    /// The "photo-ziziphus-mauritiana" asset catalog image.
    static var photoZiziphusMauritiana: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZiziphusMauritiana)
#else
        .init()
#endif
    }

    /// The "photo-zoysia-japonica" asset catalog image.
    static var photoZoysiaJaponica: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZoysiaJaponica)
#else
        .init()
#endif
    }

    /// The "photo-zoysia-matrella" asset catalog image.
    static var photoZoysiaMatrella: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .photoZoysiaMatrella)
#else
        .init()
#endif
    }

    /// The "plant-aloeVera-affected" asset catalog image.
    static var plantAloeVeraAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantAloeVeraAffected)
#else
        .init()
#endif
    }

    /// The "plant-aloeVera-healthy" asset catalog image.
    static var plantAloeVeraHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantAloeVeraHealthy)
#else
        .init()
#endif
    }

    /// The "plant-aloeVera-recovering" asset catalog image.
    static var plantAloeVeraRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantAloeVeraRecovering)
#else
        .init()
#endif
    }

    /// The "plant-fern-affected" asset catalog image.
    static var plantFernAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantFernAffected)
#else
        .init()
#endif
    }

    /// The "plant-fern-healthy" asset catalog image.
    static var plantFernHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantFernHealthy)
#else
        .init()
#endif
    }

    /// The "plant-fern-recovering" asset catalog image.
    static var plantFernRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantFernRecovering)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-affected" asset catalog image.
    static var plantMoneyPlantAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantMoneyPlantAffected)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-healthy" asset catalog image.
    static var plantMoneyPlantHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantMoneyPlantHealthy)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-pot" asset catalog image.
    static var plantMoneyPlantPot: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantMoneyPlantPot)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-recovering" asset catalog image.
    static var plantMoneyPlantRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantMoneyPlantRecovering)
#else
        .init()
#endif
    }

    /// The "plant-peaceLily-affected" asset catalog image.
    static var plantPeaceLilyAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantPeaceLilyAffected)
#else
        .init()
#endif
    }

    /// The "plant-peaceLily-healthy" asset catalog image.
    static var plantPeaceLilyHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantPeaceLilyHealthy)
#else
        .init()
#endif
    }

    /// The "plant-peaceLily-recovering" asset catalog image.
    static var plantPeaceLilyRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantPeaceLilyRecovering)
#else
        .init()
#endif
    }

    /// The "plant-snakePlant-affected" asset catalog image.
    static var plantSnakePlantAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantSnakePlantAffected)
#else
        .init()
#endif
    }

    /// The "plant-snakePlant-healthy" asset catalog image.
    static var plantSnakePlantHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantSnakePlantHealthy)
#else
        .init()
#endif
    }

    /// The "plant-snakePlant-recovering" asset catalog image.
    static var plantSnakePlantRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantSnakePlantRecovering)
#else
        .init()
#endif
    }

    /// The "plant-tomato-affected" asset catalog image.
    static var plantTomatoAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantTomatoAffected)
#else
        .init()
#endif
    }

    /// The "plant-tomato-healthy" asset catalog image.
    static var plantTomatoHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantTomatoHealthy)
#else
        .init()
#endif
    }

    /// The "plant-tomato-recovering" asset catalog image.
    static var plantTomatoRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantTomatoRecovering)
#else
        .init()
#endif
    }

    /// The "plant-tulsi-affected" asset catalog image.
    static var plantTulsiAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantTulsiAffected)
#else
        .init()
#endif
    }

    /// The "plant-tulsi-healthy" asset catalog image.
    static var plantTulsiHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantTulsiHealthy)
#else
        .init()
#endif
    }

    /// The "plant-tulsi-recovering" asset catalog image.
    static var plantTulsiRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .plantTulsiRecovering)
#else
        .init()
#endif
    }

    /// The "pot-peaceLily-affected" asset catalog image.
    static var potPeaceLilyAffected: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .potPeaceLilyAffected)
#else
        .init()
#endif
    }

    /// The "pot-peaceLily-healthy" asset catalog image.
    static var potPeaceLilyHealthy: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .potPeaceLilyHealthy)
#else
        .init()
#endif
    }

    /// The "pot-peaceLily-recovering" asset catalog image.
    static var potPeaceLilyRecovering: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .potPeaceLilyRecovering)
#else
        .init()
#endif
    }

    /// The "scrap-carrot" asset catalog image.
    static var scrapCarrot: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .scrapCarrot)
#else
        .init()
#endif
    }

    /// The "scrap-leaf" asset catalog image.
    static var scrapLeaf: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .scrapLeaf)
#else
        .init()
#endif
    }

    /// The "scrap-peel" asset catalog image.
    static var scrapPeel: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .scrapPeel)
#else
        .init()
#endif
    }

    /// The "scrap-shell" asset catalog image.
    static var scrapShell: AppKit.NSImage {
#if !targetEnvironment(macCatalyst)
        .init(resource: .scrapShell)
#else
        .init()
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    /// The "LaunchLogo" asset catalog image.
    static var launchLogo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .launchLogo)
#else
        .init()
#endif
    }

    /// The "PlantLogo" asset catalog image.
    static var plantLogo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantLogo)
#else
        .init()
#endif
    }

    /// The "PlantPotGardenLaunch" asset catalog image.
    static var plantPotGardenLaunch: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantPotGardenLaunch)
#else
        .init()
#endif
    }

    /// The "art-leaves" asset catalog image.
    static var artLeaves: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artLeaves)
#else
        .init()
#endif
    }

    /// The "art-pile" asset catalog image.
    static var artPile: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artPile)
#else
        .init()
#endif
    }

    /// The "art-wash" asset catalog image.
    static var artWash: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artWash)
#else
        .init()
#endif
    }

    /// The "art-worms" asset catalog image.
    static var artWorms: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .artWorms)
#else
        .init()
#endif
    }

    /// The "begin-plant-new" asset catalog image.
    static var beginPlantNew: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .beginPlantNew)
#else
        .init()
#endif
    }

    /// The "begin-plants-have" asset catalog image.
    static var beginPlantsHave: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .beginPlantsHave)
#else
        .init()
#endif
    }

    /// The "garden-back" asset catalog image.
    static var gardenBack: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenBack)
#else
        .init()
#endif
    }

    /// The "garden-clinic-stall" asset catalog image.
    static var gardenClinicStall: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenClinicStall)
#else
        .init()
#endif
    }

    /// The "garden-cloud" asset catalog image.
    static var gardenCloud: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenCloud)
#else
        .init()
#endif
    }

    /// The "garden-compost-station" asset catalog image.
    static var gardenCompostStation: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenCompostStation)
#else
        .init()
#endif
    }

    /// The "garden-fence-tile" asset catalog image.
    static var gardenFenceTile: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenFenceTile)
#else
        .init()
#endif
    }

    /// The "garden-front" asset catalog image.
    static var gardenFront: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenFront)
#else
        .init()
#endif
    }

    /// The "garden-front-lower" asset catalog image.
    static var gardenFrontLower: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenFrontLower)
#else
        .init()
#endif
    }

    /// The "garden-front-upper" asset catalog image.
    static var gardenFrontUpper: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenFrontUpper)
#else
        .init()
#endif
    }

    /// The "garden-gardener" asset catalog image.
    static var gardenGardener: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenGardener)
#else
        .init()
#endif
    }

    /// The "garden-gardener-basket" asset catalog image.
    static var gardenGardenerBasket: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenGardenerBasket)
#else
        .init()
#endif
    }

    /// The "garden-gardener-female" asset catalog image.
    static var gardenGardenerFemale: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenGardenerFemale)
#else
        .init()
#endif
    }

    /// The "garden-ground-lower" asset catalog image.
    static var gardenGroundLower: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenGroundLower)
#else
        .init()
#endif
    }

    /// The "garden-ground-row" asset catalog image.
    static var gardenGroundRow: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenGroundRow)
#else
        .init()
#endif
    }

    /// The "garden-ground-upper" asset catalog image.
    static var gardenGroundUpper: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenGroundUpper)
#else
        .init()
#endif
    }

    /// The "garden-mid" asset catalog image.
    static var gardenMid: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenMid)
#else
        .init()
#endif
    }

    /// The "garden-mid-lower" asset catalog image.
    static var gardenMidLower: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenMidLower)
#else
        .init()
#endif
    }

    /// The "garden-mid-row" asset catalog image.
    static var gardenMidRow: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenMidRow)
#else
        .init()
#endif
    }

    /// The "garden-mid-upper" asset catalog image.
    static var gardenMidUpper: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenMidUpper)
#else
        .init()
#endif
    }

    /// The "garden-path-tile" asset catalog image.
    static var gardenPathTile: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenPathTile)
#else
        .init()
#endif
    }

    /// The "garden-path-upper" asset catalog image.
    static var gardenPathUpper: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenPathUpper)
#else
        .init()
#endif
    }

    /// The "garden-potted" asset catalog image.
    static var gardenPotted: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenPotted)
#else
        .init()
#endif
    }

    /// The "garden-station-props" asset catalog image.
    static var gardenStationProps: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenStationProps)
#else
        .init()
#endif
    }

    /// The "garden-tree1" asset catalog image.
    static var gardenTree1: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenTree1)
#else
        .init()
#endif
    }

    /// The "garden-tree2" asset catalog image.
    static var gardenTree2: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenTree2)
#else
        .init()
#endif
    }

    /// The "garden-tree3" asset catalog image.
    static var gardenTree3: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenTree3)
#else
        .init()
#endif
    }

    /// The "garden-tree4" asset catalog image.
    static var gardenTree4: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .gardenTree4)
#else
        .init()
#endif
    }

    /// The "ingredient-banana" asset catalog image.
    static var ingredientBanana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ingredientBanana)
#else
        .init()
#endif
    }

    /// The "ingredient-eggshell" asset catalog image.
    static var ingredientEggshell: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ingredientEggshell)
#else
        .init()
#endif
    }

    /// The "ingredient-onion" asset catalog image.
    static var ingredientOnion: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ingredientOnion)
#else
        .init()
#endif
    }

    /// The "ingredient-rice" asset catalog image.
    static var ingredientRice: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .ingredientRice)
#else
        .init()
#endif
    }

    /// The "jar-banana" asset catalog image.
    static var jarBanana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .jarBanana)
#else
        .init()
#endif
    }

    /// The "jar-eggshell" asset catalog image.
    static var jarEggshell: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .jarEggshell)
#else
        .init()
#endif
    }

    /// The "jar-onion" asset catalog image.
    static var jarOnion: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .jarOnion)
#else
        .init()
#endif
    }

    /// The "jar-rice" asset catalog image.
    static var jarRice: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .jarRice)
#else
        .init()
#endif
    }

    /// The "photo-abelmoschus-esculentus" asset catalog image.
    static var photoAbelmoschusEsculentus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAbelmoschusEsculentus)
#else
        .init()
#endif
    }

    /// The "photo-acer-palmatum" asset catalog image.
    static var photoAcerPalmatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAcerPalmatum)
#else
        .init()
#endif
    }

    /// The "photo-acer-platanoides" asset catalog image.
    static var photoAcerPlatanoides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAcerPlatanoides)
#else
        .init()
#endif
    }

    /// The "photo-acer-rubrum" asset catalog image.
    static var photoAcerRubrum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAcerRubrum)
#else
        .init()
#endif
    }

    /// The "photo-acer-saccharum" asset catalog image.
    static var photoAcerSaccharum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAcerSaccharum)
#else
        .init()
#endif
    }

    /// The "photo-achillea-millefolium" asset catalog image.
    static var photoAchilleaMillefolium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAchilleaMillefolium)
#else
        .init()
#endif
    }

    /// The "photo-actinidia-chinensis" asset catalog image.
    static var photoActinidiaChinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoActinidiaChinensis)
#else
        .init()
#endif
    }

    /// The "photo-actinidia-deliciosa" asset catalog image.
    static var photoActinidiaDeliciosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoActinidiaDeliciosa)
#else
        .init()
#endif
    }

    /// The "photo-adenium-obesum" asset catalog image.
    static var photoAdeniumObesum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAdeniumObesum)
#else
        .init()
#endif
    }

    /// The "photo-adiantum-raddianum" asset catalog image.
    static var photoAdiantumRaddianum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAdiantumRaddianum)
#else
        .init()
#endif
    }

    /// The "photo-aechmea-fasciata" asset catalog image.
    static var photoAechmeaFasciata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAechmeaFasciata)
#else
        .init()
#endif
    }

    /// The "photo-african-violet" asset catalog image.
    static var photoAfricanViolet: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAfricanViolet)
#else
        .init()
#endif
    }

    /// The "photo-agave" asset catalog image.
    static var photoAgave: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAgave)
#else
        .init()
#endif
    }

    /// The "photo-agave-amica" asset catalog image.
    static var photoAgaveAmica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAgaveAmica)
#else
        .init()
#endif
    }

    /// The "photo-aglaonema" asset catalog image.
    static var photoAglaonema: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAglaonema)
#else
        .init()
#endif
    }

    /// The "photo-aglaonema-commutatum" asset catalog image.
    static var photoAglaonemaCommutatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAglaonemaCommutatum)
#else
        .init()
#endif
    }

    /// The "photo-aglaonema-costatum" asset catalog image.
    static var photoAglaonemaCostatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAglaonemaCostatum)
#else
        .init()
#endif
    }

    /// The "photo-air-plants" asset catalog image.
    static var photoAirPlants: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAirPlants)
#else
        .init()
#endif
    }

    /// The "photo-alcea-rosea" asset catalog image.
    static var photoAlceaRosea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlceaRosea)
#else
        .init()
#endif
    }

    /// The "photo-allium-cepa" asset catalog image.
    static var photoAlliumCepa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlliumCepa)
#else
        .init()
#endif
    }

    /// The "photo-allium-fistulosum" asset catalog image.
    static var photoAlliumFistulosum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlliumFistulosum)
#else
        .init()
#endif
    }

    /// The "photo-allium-porrum" asset catalog image.
    static var photoAlliumPorrum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlliumPorrum)
#else
        .init()
#endif
    }

    /// The "photo-allium-sativum" asset catalog image.
    static var photoAlliumSativum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlliumSativum)
#else
        .init()
#endif
    }

    /// The "photo-allium-schoenoprasum" asset catalog image.
    static var photoAlliumSchoenoprasum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlliumSchoenoprasum)
#else
        .init()
#endif
    }

    /// The "photo-allium-tuberosum" asset catalog image.
    static var photoAlliumTuberosum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlliumTuberosum)
#else
        .init()
#endif
    }

    /// The "photo-alocasia" asset catalog image.
    static var photoAlocasia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlocasia)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-amazonica" asset catalog image.
    static var photoAlocasiaAmazonica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlocasiaAmazonica)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-cuprea" asset catalog image.
    static var photoAlocasiaCuprea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlocasiaCuprea)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-macrorrhizos" asset catalog image.
    static var photoAlocasiaMacrorrhizos: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlocasiaMacrorrhizos)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-odora" asset catalog image.
    static var photoAlocasiaOdora: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlocasiaOdora)
#else
        .init()
#endif
    }

    /// The "photo-alocasia-zebrina" asset catalog image.
    static var photoAlocasiaZebrina: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlocasiaZebrina)
#else
        .init()
#endif
    }

    /// The "photo-aloe-vera" asset catalog image.
    static var photoAloeVera: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAloeVera)
#else
        .init()
#endif
    }

    /// The "photo-alternanthera" asset catalog image.
    static var photoAlternanthera: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAlternanthera)
#else
        .init()
#endif
    }

    /// The "photo-amaranthus-caudatus" asset catalog image.
    static var photoAmaranthusCaudatus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAmaranthusCaudatus)
#else
        .init()
#endif
    }

    /// The "photo-amaranthus-cruentus" asset catalog image.
    static var photoAmaranthusCruentus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAmaranthusCruentus)
#else
        .init()
#endif
    }

    /// The "photo-amaranthus-tricolor" asset catalog image.
    static var photoAmaranthusTricolor: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAmaranthusTricolor)
#else
        .init()
#endif
    }

    /// The "photo-amaryllis" asset catalog image.
    static var photoAmaryllis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAmaryllis)
#else
        .init()
#endif
    }

    /// The "photo-ananas-comosus" asset catalog image.
    static var photoAnanasComosus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAnanasComosus)
#else
        .init()
#endif
    }

    /// The "photo-anethum-graveolens" asset catalog image.
    static var photoAnethumGraveolens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAnethumGraveolens)
#else
        .init()
#endif
    }

    /// The "photo-annona-squamosa" asset catalog image.
    static var photoAnnonaSquamosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAnnonaSquamosa)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-andraeanum" asset catalog image.
    static var photoAnthuriumAndraeanum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAnthuriumAndraeanum)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-clarinervium" asset catalog image.
    static var photoAnthuriumClarinervium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAnthuriumClarinervium)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-crystallinum" asset catalog image.
    static var photoAnthuriumCrystallinum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAnthuriumCrystallinum)
#else
        .init()
#endif
    }

    /// The "photo-anthurium-scherzerianum" asset catalog image.
    static var photoAnthuriumScherzerianum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAnthuriumScherzerianum)
#else
        .init()
#endif
    }

    /// The "photo-antirrhinum-majus" asset catalog image.
    static var photoAntirrhinumMajus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAntirrhinumMajus)
#else
        .init()
#endif
    }

    /// The "photo-apium-graveolens" asset catalog image.
    static var photoApiumGraveolens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoApiumGraveolens)
#else
        .init()
#endif
    }

    /// The "photo-arnica-montana" asset catalog image.
    static var photoArnicaMontana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoArnicaMontana)
#else
        .init()
#endif
    }

    /// The "photo-artocarpus-heterophyllus" asset catalog image.
    static var photoArtocarpusHeterophyllus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoArtocarpusHeterophyllus)
#else
        .init()
#endif
    }

    /// The "photo-asparagus-officinalis" asset catalog image.
    static var photoAsparagusOfficinalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAsparagusOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-asparagus-setaceus" asset catalog image.
    static var photoAsparagusSetaceus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAsparagusSetaceus)
#else
        .init()
#endif
    }

    /// The "photo-aspidistra-elatior" asset catalog image.
    static var photoAspidistraElatior: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAspidistraElatior)
#else
        .init()
#endif
    }

    /// The "photo-asplenium-antiquum" asset catalog image.
    static var photoAspleniumAntiquum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAspleniumAntiquum)
#else
        .init()
#endif
    }

    /// The "photo-asplenium-nidus" asset catalog image.
    static var photoAspleniumNidus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAspleniumNidus)
#else
        .init()
#endif
    }

    /// The "photo-azadirachta-indica" asset catalog image.
    static var photoAzadirachtaIndica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoAzadirachtaIndica)
#else
        .init()
#endif
    }

    /// The "photo-bacopa-monnieri" asset catalog image.
    static var photoBacopaMonnieri: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBacopaMonnieri)
#else
        .init()
#endif
    }

    /// The "photo-bambusa-multiplex" asset catalog image.
    static var photoBambusaMultiplex: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBambusaMultiplex)
#else
        .init()
#endif
    }

    /// The "photo-bambusa-vulgaris" asset catalog image.
    static var photoBambusaVulgaris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBambusaVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-basella-alba" asset catalog image.
    static var photoBasellaAlba: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBasellaAlba)
#else
        .init()
#endif
    }

    /// The "photo-beans" asset catalog image.
    static var photoBeans: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBeans)
#else
        .init()
#endif
    }

    /// The "photo-beaucarnea-recurvata" asset catalog image.
    static var photoBeaucarneaRecurvata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBeaucarneaRecurvata)
#else
        .init()
#endif
    }

    /// The "photo-begonia" asset catalog image.
    static var photoBegonia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegonia)
#else
        .init()
#endif
    }

    /// The "photo-begonia-coccinea" asset catalog image.
    static var photoBegoniaCoccinea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaCoccinea)
#else
        .init()
#endif
    }

    /// The "photo-begonia-cucullata" asset catalog image.
    static var photoBegoniaCucullata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaCucullata)
#else
        .init()
#endif
    }

    /// The "photo-begonia-grandis" asset catalog image.
    static var photoBegoniaGrandis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaGrandis)
#else
        .init()
#endif
    }

    /// The "photo-begonia-maculata" asset catalog image.
    static var photoBegoniaMaculata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaMaculata)
#else
        .init()
#endif
    }

    /// The "photo-begonia-masoniana" asset catalog image.
    static var photoBegoniaMasoniana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaMasoniana)
#else
        .init()
#endif
    }

    /// The "photo-begonia-rex" asset catalog image.
    static var photoBegoniaRex: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaRex)
#else
        .init()
#endif
    }

    /// The "photo-begonia-rex-cultorum" asset catalog image.
    static var photoBegoniaRexCultorum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaRexCultorum)
#else
        .init()
#endif
    }

    /// The "photo-begonia-semperflorens" asset catalog image.
    static var photoBegoniaSemperflorens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBegoniaSemperflorens)
#else
        .init()
#endif
    }

    /// The "photo-beta-vulgaris" asset catalog image.
    static var photoBetaVulgaris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBetaVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-bonsai" asset catalog image.
    static var photoBonsai: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBonsai)
#else
        .init()
#endif
    }

    /// The "photo-bougainvillea-glabra" asset catalog image.
    static var photoBougainvilleaGlabra: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBougainvilleaGlabra)
#else
        .init()
#endif
    }

    /// The "photo-bougainvillea-spectabilis" asset catalog image.
    static var photoBougainvilleaSpectabilis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBougainvilleaSpectabilis)
#else
        .init()
#endif
    }

    /// The "photo-brassica-juncea" asset catalog image.
    static var photoBrassicaJuncea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBrassicaJuncea)
#else
        .init()
#endif
    }

    /// The "photo-brassica-napus" asset catalog image.
    static var photoBrassicaNapus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBrassicaNapus)
#else
        .init()
#endif
    }

    /// The "photo-brassica-oleracea" asset catalog image.
    static var photoBrassicaOleracea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBrassicaOleracea)
#else
        .init()
#endif
    }

    /// The "photo-brassica-rapa" asset catalog image.
    static var photoBrassicaRapa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBrassicaRapa)
#else
        .init()
#endif
    }

    /// The "photo-brassica-spp" asset catalog image.
    static var photoBrassicaSpp: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBrassicaSpp)
#else
        .init()
#endif
    }

    /// The "photo-buxus-microphylla" asset catalog image.
    static var photoBuxusMicrophylla: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBuxusMicrophylla)
#else
        .init()
#endif
    }

    /// The "photo-buxus-sempervirens" asset catalog image.
    static var photoBuxusSempervirens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoBuxusSempervirens)
#else
        .init()
#endif
    }

    /// The "photo-cabbage" asset catalog image.
    static var photoCabbage: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCabbage)
#else
        .init()
#endif
    }

    /// The "photo-cactus" asset catalog image.
    static var photoCactus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCactus)
#else
        .init()
#endif
    }

    /// The "photo-caladium-bicolor" asset catalog image.
    static var photoCaladiumBicolor: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCaladiumBicolor)
#else
        .init()
#endif
    }

    /// The "photo-calathea-orbifolia" asset catalog image.
    static var photoCalatheaOrbifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCalatheaOrbifolia)
#else
        .init()
#endif
    }

    /// The "photo-calathea-ornata" asset catalog image.
    static var photoCalatheaOrnata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCalatheaOrnata)
#else
        .init()
#endif
    }

    /// The "photo-calathea-veitchiana" asset catalog image.
    static var photoCalatheaVeitchiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCalatheaVeitchiana)
#else
        .init()
#endif
    }

    /// The "photo-calendula-officinalis" asset catalog image.
    static var photoCalendulaOfficinalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCalendulaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-camellia-japonica" asset catalog image.
    static var photoCamelliaJaponica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCamelliaJaponica)
#else
        .init()
#endif
    }

    /// The "photo-camellia-sasanqua" asset catalog image.
    static var photoCamelliaSasanqua: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCamelliaSasanqua)
#else
        .init()
#endif
    }

    /// The "photo-camellia-sinensis" asset catalog image.
    static var photoCamelliaSinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCamelliaSinensis)
#else
        .init()
#endif
    }

    /// The "photo-canna-flaccida" asset catalog image.
    static var photoCannaFlaccida: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCannaFlaccida)
#else
        .init()
#endif
    }

    /// The "photo-canna-generalis" asset catalog image.
    static var photoCannaGeneralis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCannaGeneralis)
#else
        .init()
#endif
    }

    /// The "photo-canna-glauca" asset catalog image.
    static var photoCannaGlauca: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCannaGlauca)
#else
        .init()
#endif
    }

    /// The "photo-canna-indica" asset catalog image.
    static var photoCannaIndica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCannaIndica)
#else
        .init()
#endif
    }

    /// The "photo-capsicum" asset catalog image.
    static var photoCapsicum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCapsicum)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-annuum" asset catalog image.
    static var photoCapsicumAnnuum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCapsicumAnnuum)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-baccatum" asset catalog image.
    static var photoCapsicumBaccatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCapsicumBaccatum)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-chinense" asset catalog image.
    static var photoCapsicumChinense: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCapsicumChinense)
#else
        .init()
#endif
    }

    /// The "photo-capsicum-frutescens" asset catalog image.
    static var photoCapsicumFrutescens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCapsicumFrutescens)
#else
        .init()
#endif
    }

    /// The "photo-carex-comans" asset catalog image.
    static var photoCarexComans: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCarexComans)
#else
        .init()
#endif
    }

    /// The "photo-carex-oshimensis" asset catalog image.
    static var photoCarexOshimensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCarexOshimensis)
#else
        .init()
#endif
    }

    /// The "photo-carex-pensylvanica" asset catalog image.
    static var photoCarexPensylvanica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCarexPensylvanica)
#else
        .init()
#endif
    }

    /// The "photo-carica-papaya" asset catalog image.
    static var photoCaricaPapaya: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCaricaPapaya)
#else
        .init()
#endif
    }

    /// The "photo-carmona-retusa" asset catalog image.
    static var photoCarmonaRetusa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCarmonaRetusa)
#else
        .init()
#endif
    }

    /// The "photo-cassia-fistula" asset catalog image.
    static var photoCassiaFistula: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCassiaFistula)
#else
        .init()
#endif
    }

    /// The "photo-catharanthus-roseus" asset catalog image.
    static var photoCatharanthusRoseus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCatharanthusRoseus)
#else
        .init()
#endif
    }

    /// The "photo-catnip" asset catalog image.
    static var photoCatnip: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCatnip)
#else
        .init()
#endif
    }

    /// The "photo-cauliflower" asset catalog image.
    static var photoCauliflower: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCauliflower)
#else
        .init()
#endif
    }

    /// The "photo-celosia-argentea" asset catalog image.
    static var photoCelosiaArgentea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCelosiaArgentea)
#else
        .init()
#endif
    }

    /// The "photo-cenchrus-alopecuroides" asset catalog image.
    static var photoCenchrusAlopecuroides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCenchrusAlopecuroides)
#else
        .init()
#endif
    }

    /// The "photo-cenchrus-setaceus" asset catalog image.
    static var photoCenchrusSetaceus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCenchrusSetaceus)
#else
        .init()
#endif
    }

    /// The "photo-centella-asiatica" asset catalog image.
    static var photoCentellaAsiatica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCentellaAsiatica)
#else
        .init()
#endif
    }

    /// The "photo-ceropegia-woodii" asset catalog image.
    static var photoCeropegiaWoodii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCeropegiaWoodii)
#else
        .init()
#endif
    }

    /// The "photo-cestrum-nocturnum" asset catalog image.
    static var photoCestrumNocturnum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCestrumNocturnum)
#else
        .init()
#endif
    }

    /// The "photo-chamaedorea-elegans" asset catalog image.
    static var photoChamaedoreaElegans: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChamaedoreaElegans)
#else
        .init()
#endif
    }

    /// The "photo-chamaedorea-seifrizii" asset catalog image.
    static var photoChamaedoreaSeifrizii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChamaedoreaSeifrizii)
#else
        .init()
#endif
    }

    /// The "photo-chamaemelum-nobile" asset catalog image.
    static var photoChamaemelumNobile: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChamaemelumNobile)
#else
        .init()
#endif
    }

    /// The "photo-chives" asset catalog image.
    static var photoChives: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChives)
#else
        .init()
#endif
    }

    /// The "photo-chlorophytum-comosum" asset catalog image.
    static var photoChlorophytumComosum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChlorophytumComosum)
#else
        .init()
#endif
    }

    /// The "photo-chrysanthemum-indicum" asset catalog image.
    static var photoChrysanthemumIndicum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChrysanthemumIndicum)
#else
        .init()
#endif
    }

    /// The "photo-chrysanthemum-morifolium" asset catalog image.
    static var photoChrysanthemumMorifolium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChrysanthemumMorifolium)
#else
        .init()
#endif
    }

    /// The "photo-chrysopogon-zizanioides" asset catalog image.
    static var photoChrysopogonZizanioides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoChrysopogonZizanioides)
#else
        .init()
#endif
    }

    /// The "photo-citrus-aurantiifolia" asset catalog image.
    static var photoCitrusAurantiifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCitrusAurantiifolia)
#else
        .init()
#endif
    }

    /// The "photo-citrus-limon" asset catalog image.
    static var photoCitrusLimon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCitrusLimon)
#else
        .init()
#endif
    }

    /// The "photo-citrus-microcarpa" asset catalog image.
    static var photoCitrusMicrocarpa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCitrusMicrocarpa)
#else
        .init()
#endif
    }

    /// The "photo-citrus-reticulata" asset catalog image.
    static var photoCitrusReticulata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCitrusReticulata)
#else
        .init()
#endif
    }

    /// The "photo-citrus-sinensis" asset catalog image.
    static var photoCitrusSinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCitrusSinensis)
#else
        .init()
#endif
    }

    /// The "photo-clematis-armandii" asset catalog image.
    static var photoClematisArmandii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoClematisArmandii)
#else
        .init()
#endif
    }

    /// The "photo-clematis-florida" asset catalog image.
    static var photoClematisFlorida: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoClematisFlorida)
#else
        .init()
#endif
    }

    /// The "photo-clematis-montana" asset catalog image.
    static var photoClematisMontana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoClematisMontana)
#else
        .init()
#endif
    }

    /// The "photo-clematis-tangutica" asset catalog image.
    static var photoClematisTangutica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoClematisTangutica)
#else
        .init()
#endif
    }

    /// The "photo-clematis-vitalba" asset catalog image.
    static var photoClematisVitalba: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoClematisVitalba)
#else
        .init()
#endif
    }

    /// The "photo-clerodendrum-thomsoniae" asset catalog image.
    static var photoClerodendrumThomsoniae: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoClerodendrumThomsoniae)
#else
        .init()
#endif
    }

    /// The "photo-cocos-nucifera" asset catalog image.
    static var photoCocosNucifera: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCocosNucifera)
#else
        .init()
#endif
    }

    /// The "photo-codiaeum-variegatum" asset catalog image.
    static var photoCodiaeumVariegatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCodiaeumVariegatum)
#else
        .init()
#endif
    }

    /// The "photo-colocasia-esculenta" asset catalog image.
    static var photoColocasiaEsculenta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoColocasiaEsculenta)
#else
        .init()
#endif
    }

    /// The "photo-cordyline" asset catalog image.
    static var photoCordyline: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCordyline)
#else
        .init()
#endif
    }

    /// The "photo-coriandrum-sativum" asset catalog image.
    static var photoCoriandrumSativum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCoriandrumSativum)
#else
        .init()
#endif
    }

    /// The "photo-cortaderia-selloana" asset catalog image.
    static var photoCortaderiaSelloana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCortaderiaSelloana)
#else
        .init()
#endif
    }

    /// The "photo-cosmos-bipinnatus" asset catalog image.
    static var photoCosmosBipinnatus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCosmosBipinnatus)
#else
        .init()
#endif
    }

    /// The "photo-cosmos-sulphureus" asset catalog image.
    static var photoCosmosSulphureus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCosmosSulphureus)
#else
        .init()
#endif
    }

    /// The "photo-crassula-ovata" asset catalog image.
    static var photoCrassulaOvata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCrassulaOvata)
#else
        .init()
#endif
    }

    /// The "photo-crassulaceae-mix" asset catalog image.
    static var photoCrassulaceaeMix: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCrassulaceaeMix)
#else
        .init()
#endif
    }

    /// The "photo-creeping-fig" asset catalog image.
    static var photoCreepingFig: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCreepingFig)
#else
        .init()
#endif
    }

    /// The "photo-crossandra-infundibuliformis" asset catalog image.
    static var photoCrossandraInfundibuliformis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCrossandraInfundibuliformis)
#else
        .init()
#endif
    }

    /// The "photo-cucumis-sativus" asset catalog image.
    static var photoCucumisSativus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCucumisSativus)
#else
        .init()
#endif
    }

    /// The "photo-cucurbita-maxima" asset catalog image.
    static var photoCucurbitaMaxima: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCucurbitaMaxima)
#else
        .init()
#endif
    }

    /// The "photo-cucurbita-moschata" asset catalog image.
    static var photoCucurbitaMoschata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCucurbitaMoschata)
#else
        .init()
#endif
    }

    /// The "photo-cucurbita-pepo" asset catalog image.
    static var photoCucurbitaPepo: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCucurbitaPepo)
#else
        .init()
#endif
    }

    /// The "photo-cupressus-macrocarpa" asset catalog image.
    static var photoCupressusMacrocarpa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCupressusMacrocarpa)
#else
        .init()
#endif
    }

    /// The "photo-cupressus-sempervirens" asset catalog image.
    static var photoCupressusSempervirens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCupressusSempervirens)
#else
        .init()
#endif
    }

    /// The "photo-curcuma-longa" asset catalog image.
    static var photoCurcumaLonga: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCurcumaLonga)
#else
        .init()
#endif
    }

    /// The "photo-curio-rowleyanus" asset catalog image.
    static var photoCurioRowleyanus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCurioRowleyanus)
#else
        .init()
#endif
    }

    /// The "photo-cycas-circinalis" asset catalog image.
    static var photoCycasCircinalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCycasCircinalis)
#else
        .init()
#endif
    }

    /// The "photo-cycas-revoluta" asset catalog image.
    static var photoCycasRevoluta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCycasRevoluta)
#else
        .init()
#endif
    }

    /// The "photo-cyclamen" asset catalog image.
    static var photoCyclamen: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCyclamen)
#else
        .init()
#endif
    }

    /// The "photo-cymbidium-ensifolium" asset catalog image.
    static var photoCymbidiumEnsifolium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCymbidiumEnsifolium)
#else
        .init()
#endif
    }

    /// The "photo-cymbopogon-citratus" asset catalog image.
    static var photoCymbopogonCitratus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCymbopogonCitratus)
#else
        .init()
#endif
    }

    /// The "photo-cymbopogon-nardus" asset catalog image.
    static var photoCymbopogonNardus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCymbopogonNardus)
#else
        .init()
#endif
    }

    /// The "photo-cynodon-dactylon" asset catalog image.
    static var photoCynodonDactylon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCynodonDactylon)
#else
        .init()
#endif
    }

    /// The "photo-cyperus-papyrus" asset catalog image.
    static var photoCyperusPapyrus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoCyperusPapyrus)
#else
        .init()
#endif
    }

    /// The "photo-dahlia-coccinea" asset catalog image.
    static var photoDahliaCoccinea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDahliaCoccinea)
#else
        .init()
#endif
    }

    /// The "photo-dahlia-imperialis" asset catalog image.
    static var photoDahliaImperialis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDahliaImperialis)
#else
        .init()
#endif
    }

    /// The "photo-dahlia-pinnata" asset catalog image.
    static var photoDahliaPinnata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDahliaPinnata)
#else
        .init()
#endif
    }

    /// The "photo-daucus-carota" asset catalog image.
    static var photoDaucusCarota: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDaucusCarota)
#else
        .init()
#endif
    }

    /// The "photo-delonix-regia" asset catalog image.
    static var photoDelonixRegia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDelonixRegia)
#else
        .init()
#endif
    }

    /// The "photo-delphinium-elatum" asset catalog image.
    static var photoDelphiniumElatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDelphiniumElatum)
#else
        .init()
#endif
    }

    /// The "photo-dendrobium-nobile" asset catalog image.
    static var photoDendrobiumNobile: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDendrobiumNobile)
#else
        .init()
#endif
    }

    /// The "photo-dendrocalamus-strictus" asset catalog image.
    static var photoDendrocalamusStrictus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDendrocalamusStrictus)
#else
        .init()
#endif
    }

    /// The "photo-dianthus-barbatus" asset catalog image.
    static var photoDianthusBarbatus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDianthusBarbatus)
#else
        .init()
#endif
    }

    /// The "photo-dianthus-caryophyllus" asset catalog image.
    static var photoDianthusCaryophyllus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDianthusCaryophyllus)
#else
        .init()
#endif
    }

    /// The "photo-dianthus-chinensis" asset catalog image.
    static var photoDianthusChinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDianthusChinensis)
#else
        .init()
#endif
    }

    /// The "photo-dieffenbachia-amoena" asset catalog image.
    static var photoDieffenbachiaAmoena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDieffenbachiaAmoena)
#else
        .init()
#endif
    }

    /// The "photo-dieffenbachia-seguine" asset catalog image.
    static var photoDieffenbachiaSeguine: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDieffenbachiaSeguine)
#else
        .init()
#endif
    }

    /// The "photo-digitalis-purpurea" asset catalog image.
    static var photoDigitalisPurpurea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDigitalisPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-dionaea-muscipula" asset catalog image.
    static var photoDionaeaMuscipula: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDionaeaMuscipula)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-angolensis" asset catalog image.
    static var photoDracaenaAngolensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaAngolensis)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-deremensis" asset catalog image.
    static var photoDracaenaDeremensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaDeremensis)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-draco" asset catalog image.
    static var photoDracaenaDraco: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaDraco)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-fragrans" asset catalog image.
    static var photoDracaenaFragrans: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaFragrans)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-marginata" asset catalog image.
    static var photoDracaenaMarginata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaMarginata)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-reflexa" asset catalog image.
    static var photoDracaenaReflexa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaReflexa)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-sanderiana" asset catalog image.
    static var photoDracaenaSanderiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaSanderiana)
#else
        .init()
#endif
    }

    /// The "photo-dracaena-trifasciata" asset catalog image.
    static var photoDracaenaTrifasciata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDracaenaTrifasciata)
#else
        .init()
#endif
    }

    /// The "photo-drosera-capensis" asset catalog image.
    static var photoDroseraCapensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDroseraCapensis)
#else
        .init()
#endif
    }

    /// The "photo-drosera-rotundifolia" asset catalog image.
    static var photoDroseraRotundifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDroseraRotundifolia)
#else
        .init()
#endif
    }

    /// The "photo-duranta" asset catalog image.
    static var photoDuranta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDuranta)
#else
        .init()
#endif
    }

    /// The "photo-dypsis-lutescens" asset catalog image.
    static var photoDypsisLutescens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoDypsisLutescens)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-agavoides" asset catalog image.
    static var photoEcheveriaAgavoides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEcheveriaAgavoides)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-elegans" asset catalog image.
    static var photoEcheveriaElegans: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEcheveriaElegans)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-pulvinata" asset catalog image.
    static var photoEcheveriaPulvinata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEcheveriaPulvinata)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-secunda" asset catalog image.
    static var photoEcheveriaSecunda: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEcheveriaSecunda)
#else
        .init()
#endif
    }

    /// The "photo-echeveria-setosa" asset catalog image.
    static var photoEcheveriaSetosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEcheveriaSetosa)
#else
        .init()
#endif
    }

    /// The "photo-echinacea-angustifolia" asset catalog image.
    static var photoEchinaceaAngustifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEchinaceaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-echinacea-pallida" asset catalog image.
    static var photoEchinaceaPallida: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEchinaceaPallida)
#else
        .init()
#endif
    }

    /// The "photo-echinacea-purpurea" asset catalog image.
    static var photoEchinaceaPurpurea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEchinaceaPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-echinocactus-grusonii" asset catalog image.
    static var photoEchinocactusGrusonii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEchinocactusGrusonii)
#else
        .init()
#endif
    }

    /// The "photo-epipremnum-aureum" asset catalog image.
    static var photoEpipremnumAureum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoEpipremnumAureum)
#else
        .init()
#endif
    }

    /// The "photo-eruca-vesicaria" asset catalog image.
    static var photoErucaVesicaria: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoErucaVesicaria)
#else
        .init()
#endif
    }

    /// The "photo-fargesia-murielae" asset catalog image.
    static var photoFargesiaMurielae: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFargesiaMurielae)
#else
        .init()
#endif
    }

    /// The "photo-fennel" asset catalog image.
    static var photoFennel: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFennel)
#else
        .init()
#endif
    }

    /// The "photo-ferocactus-cylindraceus" asset catalog image.
    static var photoFerocactusCylindraceus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFerocactusCylindraceus)
#else
        .init()
#endif
    }

    /// The "photo-ferocactus-wislizeni" asset catalog image.
    static var photoFerocactusWislizeni: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFerocactusWislizeni)
#else
        .init()
#endif
    }

    /// The "photo-ficus-benghalensis" asset catalog image.
    static var photoFicusBenghalensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFicusBenghalensis)
#else
        .init()
#endif
    }

    /// The "photo-ficus-benjamina" asset catalog image.
    static var photoFicusBenjamina: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFicusBenjamina)
#else
        .init()
#endif
    }

    /// The "photo-ficus-carica" asset catalog image.
    static var photoFicusCarica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFicusCarica)
#else
        .init()
#endif
    }

    /// The "photo-ficus-elastica" asset catalog image.
    static var photoFicusElastica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFicusElastica)
#else
        .init()
#endif
    }

    /// The "photo-ficus-lyrata" asset catalog image.
    static var photoFicusLyrata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFicusLyrata)
#else
        .init()
#endif
    }

    /// The "photo-ficus-microcarpa" asset catalog image.
    static var photoFicusMicrocarpa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFicusMicrocarpa)
#else
        .init()
#endif
    }

    /// The "photo-ficus-religiosa" asset catalog image.
    static var photoFicusReligiosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFicusReligiosa)
#else
        .init()
#endif
    }

    /// The "photo-fittonia-albivenis" asset catalog image.
    static var photoFittoniaAlbivenis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFittoniaAlbivenis)
#else
        .init()
#endif
    }

    /// The "photo-fittonia-verschaffeltii" asset catalog image.
    static var photoFittoniaVerschaffeltii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFittoniaVerschaffeltii)
#else
        .init()
#endif
    }

    /// The "photo-foeniculum-vulgare" asset catalog image.
    static var photoFoeniculumVulgare: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFoeniculumVulgare)
#else
        .init()
#endif
    }

    /// The "photo-fragaria" asset catalog image.
    static var photoFragaria: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFragaria)
#else
        .init()
#endif
    }

    /// The "photo-fragaria-ananassa" asset catalog image.
    static var photoFragariaAnanassa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFragariaAnanassa)
#else
        .init()
#endif
    }

    /// The "photo-fragaria-vesca" asset catalog image.
    static var photoFragariaVesca: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFragariaVesca)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia" asset catalog image.
    static var photoFuchsia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFuchsia)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia-excorticata" asset catalog image.
    static var photoFuchsiaExcorticata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFuchsiaExcorticata)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia-magellanica" asset catalog image.
    static var photoFuchsiaMagellanica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFuchsiaMagellanica)
#else
        .init()
#endif
    }

    /// The "photo-fuchsia-triphylla" asset catalog image.
    static var photoFuchsiaTriphylla: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoFuchsiaTriphylla)
#else
        .init()
#endif
    }

    /// The "photo-gaillardia-pulchella" asset catalog image.
    static var photoGaillardiaPulchella: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGaillardiaPulchella)
#else
        .init()
#endif
    }

    /// The "photo-gardenia-jasminoides" asset catalog image.
    static var photoGardeniaJasminoides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGardeniaJasminoides)
#else
        .init()
#endif
    }

    /// The "photo-gerbera-jamesonii" asset catalog image.
    static var photoGerberaJamesonii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGerberaJamesonii)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-communis" asset catalog image.
    static var photoGladiolusCommunis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGladiolusCommunis)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-dalenii" asset catalog image.
    static var photoGladiolusDalenii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGladiolusDalenii)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-hybridus" asset catalog image.
    static var photoGladiolusHybridus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGladiolusHybridus)
#else
        .init()
#endif
    }

    /// The "photo-gladiolus-italicus" asset catalog image.
    static var photoGladiolusItalicus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGladiolusItalicus)
#else
        .init()
#endif
    }

    /// The "photo-glebionis-coronaria" asset catalog image.
    static var photoGlebionisCoronaria: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGlebionisCoronaria)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-insignis" asset catalog image.
    static var photoGoeppertiaInsignis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGoeppertiaInsignis)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-makoyana" asset catalog image.
    static var photoGoeppertiaMakoyana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGoeppertiaMakoyana)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-orbifolia" asset catalog image.
    static var photoGoeppertiaOrbifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGoeppertiaOrbifolia)
#else
        .init()
#endif
    }

    /// The "photo-goeppertia-warszewiczii" asset catalog image.
    static var photoGoeppertiaWarszewiczii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGoeppertiaWarszewiczii)
#else
        .init()
#endif
    }

    /// The "photo-gomphrena" asset catalog image.
    static var photoGomphrena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGomphrena)
#else
        .init()
#endif
    }

    /// The "photo-guzmania-lingulata" asset catalog image.
    static var photoGuzmaniaLingulata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoGuzmaniaLingulata)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-attenuata" asset catalog image.
    static var photoHaworthiaAttenuata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHaworthiaAttenuata)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-cooperi" asset catalog image.
    static var photoHaworthiaCooperi: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHaworthiaCooperi)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-fasciata" asset catalog image.
    static var photoHaworthiaFasciata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHaworthiaFasciata)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-limifolia" asset catalog image.
    static var photoHaworthiaLimifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHaworthiaLimifolia)
#else
        .init()
#endif
    }

    /// The "photo-haworthia-retusa" asset catalog image.
    static var photoHaworthiaRetusa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHaworthiaRetusa)
#else
        .init()
#endif
    }

    /// The "photo-haworthiopsis-attenuata" asset catalog image.
    static var photoHaworthiopsisAttenuata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHaworthiopsisAttenuata)
#else
        .init()
#endif
    }

    /// The "photo-hedera-helix" asset catalog image.
    static var photoHederaHelix: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHederaHelix)
#else
        .init()
#endif
    }

    /// The "photo-helianthus-annuus" asset catalog image.
    static var photoHelianthusAnnuus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHelianthusAnnuus)
#else
        .init()
#endif
    }

    /// The "photo-heliconia-bihai" asset catalog image.
    static var photoHeliconiaBihai: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHeliconiaBihai)
#else
        .init()
#endif
    }

    /// The "photo-heliconia-psittacorum" asset catalog image.
    static var photoHeliconiaPsittacorum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHeliconiaPsittacorum)
#else
        .init()
#endif
    }

    /// The "photo-heliconia-rostrata" asset catalog image.
    static var photoHeliconiaRostrata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHeliconiaRostrata)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-mutabilis" asset catalog image.
    static var photoHibiscusMutabilis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHibiscusMutabilis)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-rosa-sinensis" asset catalog image.
    static var photoHibiscusRosaSinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHibiscusRosaSinensis)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-sabdariffa" asset catalog image.
    static var photoHibiscusSabdariffa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHibiscusSabdariffa)
#else
        .init()
#endif
    }

    /// The "photo-hibiscus-syriacus" asset catalog image.
    static var photoHibiscusSyriacus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHibiscusSyriacus)
#else
        .init()
#endif
    }

    /// The "photo-homalomena" asset catalog image.
    static var photoHomalomena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHomalomena)
#else
        .init()
#endif
    }

    /// The "photo-hosta-plantaginea" asset catalog image.
    static var photoHostaPlantaginea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHostaPlantaginea)
#else
        .init()
#endif
    }

    /// The "photo-hosta-sieboldiana" asset catalog image.
    static var photoHostaSieboldiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHostaSieboldiana)
#else
        .init()
#endif
    }

    /// The "photo-hosta-ventricosa" asset catalog image.
    static var photoHostaVentricosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHostaVentricosa)
#else
        .init()
#endif
    }

    /// The "photo-howea-forsteriana" asset catalog image.
    static var photoHoweaForsteriana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHoweaForsteriana)
#else
        .init()
#endif
    }

    /// The "photo-hoya-australis" asset catalog image.
    static var photoHoyaAustralis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHoyaAustralis)
#else
        .init()
#endif
    }

    /// The "photo-hoya-carnosa" asset catalog image.
    static var photoHoyaCarnosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHoyaCarnosa)
#else
        .init()
#endif
    }

    /// The "photo-hoya-kerrii" asset catalog image.
    static var photoHoyaKerrii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHoyaKerrii)
#else
        .init()
#endif
    }

    /// The "photo-hoya-pubicalyx" asset catalog image.
    static var photoHoyaPubicalyx: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHoyaPubicalyx)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea" asset catalog image.
    static var photoHydrangea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHydrangea)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-arborescens" asset catalog image.
    static var photoHydrangeaArborescens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHydrangeaArborescens)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-macrophylla" asset catalog image.
    static var photoHydrangeaMacrophylla: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHydrangeaMacrophylla)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-paniculata" asset catalog image.
    static var photoHydrangeaPaniculata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHydrangeaPaniculata)
#else
        .init()
#endif
    }

    /// The "photo-hydrangea-quercifolia" asset catalog image.
    static var photoHydrangeaQuercifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHydrangeaQuercifolia)
#else
        .init()
#endif
    }

    /// The "photo-hylotelephium-spectabile" asset catalog image.
    static var photoHylotelephiumSpectabile: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHylotelephiumSpectabile)
#else
        .init()
#endif
    }

    /// The "photo-hypoestes-phyllostachya" asset catalog image.
    static var photoHypoestesPhyllostachya: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoHypoestesPhyllostachya)
#else
        .init()
#endif
    }

    /// The "photo-impatiens-balsamina" asset catalog image.
    static var photoImpatiensBalsamina: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoImpatiensBalsamina)
#else
        .init()
#endif
    }

    /// The "photo-impatiens-hawkeri" asset catalog image.
    static var photoImpatiensHawkeri: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoImpatiensHawkeri)
#else
        .init()
#endif
    }

    /// The "photo-impatiens-walleriana" asset catalog image.
    static var photoImpatiensWalleriana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoImpatiensWalleriana)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-batatas" asset catalog image.
    static var photoIpomoeaBatatas: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIpomoeaBatatas)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-indica" asset catalog image.
    static var photoIpomoeaIndica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIpomoeaIndica)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-nil" asset catalog image.
    static var photoIpomoeaNil: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIpomoeaNil)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-purpurea" asset catalog image.
    static var photoIpomoeaPurpurea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIpomoeaPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-ipomoea-tricolor" asset catalog image.
    static var photoIpomoeaTricolor: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIpomoeaTricolor)
#else
        .init()
#endif
    }

    /// The "photo-iris-ensata" asset catalog image.
    static var photoIrisEnsata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIrisEnsata)
#else
        .init()
#endif
    }

    /// The "photo-iris-germanica" asset catalog image.
    static var photoIrisGermanica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIrisGermanica)
#else
        .init()
#endif
    }

    /// The "photo-iris-pseudacorus" asset catalog image.
    static var photoIrisPseudacorus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIrisPseudacorus)
#else
        .init()
#endif
    }

    /// The "photo-iris-reticulata" asset catalog image.
    static var photoIrisReticulata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIrisReticulata)
#else
        .init()
#endif
    }

    /// The "photo-iris-sibirica" asset catalog image.
    static var photoIrisSibirica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIrisSibirica)
#else
        .init()
#endif
    }

    /// The "photo-ixora-coccinea" asset catalog image.
    static var photoIxoraCoccinea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoIxoraCoccinea)
#else
        .init()
#endif
    }

    /// The "photo-jacaranda-mimosifolia" asset catalog image.
    static var photoJacarandaMimosifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJacarandaMimosifolia)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-grandiflorum" asset catalog image.
    static var photoJasminumGrandiflorum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJasminumGrandiflorum)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-multiflorum" asset catalog image.
    static var photoJasminumMultiflorum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJasminumMultiflorum)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-officinale" asset catalog image.
    static var photoJasminumOfficinale: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJasminumOfficinale)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-polyanthum" asset catalog image.
    static var photoJasminumPolyanthum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJasminumPolyanthum)
#else
        .init()
#endif
    }

    /// The "photo-jasminum-sambac" asset catalog image.
    static var photoJasminumSambac: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJasminumSambac)
#else
        .init()
#endif
    }

    /// The "photo-juniperus-chinensis" asset catalog image.
    static var photoJuniperusChinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJuniperusChinensis)
#else
        .init()
#endif
    }

    /// The "photo-juniperus-procumbens" asset catalog image.
    static var photoJuniperusProcumbens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoJuniperusProcumbens)
#else
        .init()
#endif
    }

    /// The "photo-kalanchoe" asset catalog image.
    static var photoKalanchoe: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoKalanchoe)
#else
        .init()
#endif
    }

    /// The "photo-lactuca-sativa" asset catalog image.
    static var photoLactucaSativa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLactucaSativa)
#else
        .init()
#endif
    }

    /// The "photo-lagenaria-siceraria" asset catalog image.
    static var photoLagenariaSiceraria: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLagenariaSiceraria)
#else
        .init()
#endif
    }

    /// The "photo-lagerstroemia-indica" asset catalog image.
    static var photoLagerstroemiaIndica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLagerstroemiaIndica)
#else
        .init()
#endif
    }

    /// The "photo-lagerstroemia-speciosa" asset catalog image.
    static var photoLagerstroemiaSpeciosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLagerstroemiaSpeciosa)
#else
        .init()
#endif
    }

    /// The "photo-lantana-camara" asset catalog image.
    static var photoLantanaCamara: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLantanaCamara)
#else
        .init()
#endif
    }

    /// The "photo-lathyrus-odoratus" asset catalog image.
    static var photoLathyrusOdoratus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLathyrusOdoratus)
#else
        .init()
#endif
    }

    /// The "photo-laurus-nobilis" asset catalog image.
    static var photoLaurusNobilis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLaurusNobilis)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-angustifolia" asset catalog image.
    static var photoLavandulaAngustifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLavandulaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-dentata" asset catalog image.
    static var photoLavandulaDentata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLavandulaDentata)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-latifolia" asset catalog image.
    static var photoLavandulaLatifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLavandulaLatifolia)
#else
        .init()
#endif
    }

    /// The "photo-lavandula-stoechas" asset catalog image.
    static var photoLavandulaStoechas: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLavandulaStoechas)
#else
        .init()
#endif
    }

    /// The "photo-lawsonia-inermis" asset catalog image.
    static var photoLawsoniaInermis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLawsoniaInermis)
#else
        .init()
#endif
    }

    /// The "photo-lemon-verbena" asset catalog image.
    static var photoLemonVerbena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLemonVerbena)
#else
        .init()
#endif
    }

    /// The "photo-lettuce" asset catalog image.
    static var photoLettuce: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLettuce)
#else
        .init()
#endif
    }

    /// The "photo-ligustrum-lucidum" asset catalog image.
    static var photoLigustrumLucidum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLigustrumLucidum)
#else
        .init()
#endif
    }

    /// The "photo-ligustrum-ovalifolium" asset catalog image.
    static var photoLigustrumOvalifolium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLigustrumOvalifolium)
#else
        .init()
#endif
    }

    /// The "photo-ligustrum-vulgare" asset catalog image.
    static var photoLigustrumVulgare: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLigustrumVulgare)
#else
        .init()
#endif
    }

    /// The "photo-lilium-bulbiferum" asset catalog image.
    static var photoLiliumBulbiferum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLiliumBulbiferum)
#else
        .init()
#endif
    }

    /// The "photo-lilium-candidum" asset catalog image.
    static var photoLiliumCandidum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLiliumCandidum)
#else
        .init()
#endif
    }

    /// The "photo-lilium-hybrid" asset catalog image.
    static var photoLiliumHybrid: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLiliumHybrid)
#else
        .init()
#endif
    }

    /// The "photo-lilium-lancifolium" asset catalog image.
    static var photoLiliumLancifolium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLiliumLancifolium)
#else
        .init()
#endif
    }

    /// The "photo-lilium-longiflorum" asset catalog image.
    static var photoLiliumLongiflorum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLiliumLongiflorum)
#else
        .init()
#endif
    }

    /// The "photo-lilium-regale" asset catalog image.
    static var photoLiliumRegale: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLiliumRegale)
#else
        .init()
#endif
    }

    /// The "photo-lily" asset catalog image.
    static var photoLily: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLily)
#else
        .init()
#endif
    }

    /// The "photo-lipstick-plant" asset catalog image.
    static var photoLipstickPlant: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLipstickPlant)
#else
        .init()
#endif
    }

    /// The "photo-litchi-chinensis" asset catalog image.
    static var photoLitchiChinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLitchiChinensis)
#else
        .init()
#endif
    }

    /// The "photo-lithops-aucampiae" asset catalog image.
    static var photoLithopsAucampiae: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLithopsAucampiae)
#else
        .init()
#endif
    }

    /// The "photo-luffa-acutangula" asset catalog image.
    static var photoLuffaAcutangula: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLuffaAcutangula)
#else
        .init()
#endif
    }

    /// The "photo-luffa-aegyptiaca" asset catalog image.
    static var photoLuffaAegyptiaca: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLuffaAegyptiaca)
#else
        .init()
#endif
    }

    /// The "photo-lupinus-polyphyllus" asset catalog image.
    static var photoLupinusPolyphyllus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoLupinusPolyphyllus)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-grandiflora" asset catalog image.
    static var photoMagnoliaGrandiflora: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMagnoliaGrandiflora)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-liliiflora" asset catalog image.
    static var photoMagnoliaLiliiflora: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMagnoliaLiliiflora)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-soulangeana" asset catalog image.
    static var photoMagnoliaSoulangeana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMagnoliaSoulangeana)
#else
        .init()
#endif
    }

    /// The "photo-magnolia-stellata" asset catalog image.
    static var photoMagnoliaStellata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMagnoliaStellata)
#else
        .init()
#endif
    }

    /// The "photo-majesty-palm" asset catalog image.
    static var photoMajestyPalm: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMajestyPalm)
#else
        .init()
#endif
    }

    /// The "photo-malus-domestica" asset catalog image.
    static var photoMalusDomestica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMalusDomestica)
#else
        .init()
#endif
    }

    /// The "photo-mangifera-indica" asset catalog image.
    static var photoMangiferaIndica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMangiferaIndica)
#else
        .init()
#endif
    }

    /// The "photo-manilkara-zapota" asset catalog image.
    static var photoManilkaraZapota: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoManilkaraZapota)
#else
        .init()
#endif
    }

    /// The "photo-maranta-arundinacea" asset catalog image.
    static var photoMarantaArundinacea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMarantaArundinacea)
#else
        .init()
#endif
    }

    /// The "photo-maranta-leuconeura" asset catalog image.
    static var photoMarantaLeuconeura: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMarantaLeuconeura)
#else
        .init()
#endif
    }

    /// The "photo-marjoram" asset catalog image.
    static var photoMarjoram: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMarjoram)
#else
        .init()
#endif
    }

    /// The "photo-matricaria-chamomilla" asset catalog image.
    static var photoMatricariaChamomilla: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMatricariaChamomilla)
#else
        .init()
#endif
    }

    /// The "photo-melissa-officinalis" asset catalog image.
    static var photoMelissaOfficinalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMelissaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-mentha" asset catalog image.
    static var photoMentha: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMentha)
#else
        .init()
#endif
    }

    /// The "photo-mentha-arvensis" asset catalog image.
    static var photoMenthaArvensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMenthaArvensis)
#else
        .init()
#endif
    }

    /// The "photo-mentha-piperita" asset catalog image.
    static var photoMenthaPiperita: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMenthaPiperita)
#else
        .init()
#endif
    }

    /// The "photo-mentha-pulegium" asset catalog image.
    static var photoMenthaPulegium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMenthaPulegium)
#else
        .init()
#endif
    }

    /// The "photo-mentha-spicata" asset catalog image.
    static var photoMenthaSpicata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMenthaSpicata)
#else
        .init()
#endif
    }

    /// The "photo-meyer-lemon" asset catalog image.
    static var photoMeyerLemon: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMeyerLemon)
#else
        .init()
#endif
    }

    /// The "photo-mimosa-pudica" asset catalog image.
    static var photoMimosaPudica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMimosaPudica)
#else
        .init()
#endif
    }

    /// The "photo-momordica-charantia" asset catalog image.
    static var photoMomordicaCharantia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMomordicaCharantia)
#else
        .init()
#endif
    }

    /// The "photo-monstera-adansonii" asset catalog image.
    static var photoMonsteraAdansonii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMonsteraAdansonii)
#else
        .init()
#endif
    }

    /// The "photo-monstera-deliciosa" asset catalog image.
    static var photoMonsteraDeliciosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMonsteraDeliciosa)
#else
        .init()
#endif
    }

    /// The "photo-monstera-dubia" asset catalog image.
    static var photoMonsteraDubia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMonsteraDubia)
#else
        .init()
#endif
    }

    /// The "photo-monstera-obliqua" asset catalog image.
    static var photoMonsteraObliqua: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMonsteraObliqua)
#else
        .init()
#endif
    }

    /// The "photo-moringa-oleifera" asset catalog image.
    static var photoMoringaOleifera: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMoringaOleifera)
#else
        .init()
#endif
    }

    /// The "photo-morus-alba" asset catalog image.
    static var photoMorusAlba: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMorusAlba)
#else
        .init()
#endif
    }

    /// The "photo-morus-nigra" asset catalog image.
    static var photoMorusNigra: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMorusNigra)
#else
        .init()
#endif
    }

    /// The "photo-morus-rubra" asset catalog image.
    static var photoMorusRubra: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMorusRubra)
#else
        .init()
#endif
    }

    /// The "photo-murraya-koenigii" asset catalog image.
    static var photoMurrayaKoenigii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMurrayaKoenigii)
#else
        .init()
#endif
    }

    /// The "photo-musa-acuminata" asset catalog image.
    static var photoMusaAcuminata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMusaAcuminata)
#else
        .init()
#endif
    }

    /// The "photo-musa-balbisiana" asset catalog image.
    static var photoMusaBalbisiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMusaBalbisiana)
#else
        .init()
#endif
    }

    /// The "photo-musa-paradisiaca" asset catalog image.
    static var photoMusaParadisiaca: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoMusaParadisiaca)
#else
        .init()
#endif
    }

    /// The "photo-narcissus-poeticus" asset catalog image.
    static var photoNarcissusPoeticus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNarcissusPoeticus)
#else
        .init()
#endif
    }

    /// The "photo-narcissus-pseudonarcissus" asset catalog image.
    static var photoNarcissusPseudonarcissus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNarcissusPseudonarcissus)
#else
        .init()
#endif
    }

    /// The "photo-narcissus-tazetta" asset catalog image.
    static var photoNarcissusTazetta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNarcissusTazetta)
#else
        .init()
#endif
    }

    /// The "photo-nelumbo-nucifera" asset catalog image.
    static var photoNelumboNucifera: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNelumboNucifera)
#else
        .init()
#endif
    }

    /// The "photo-neoregelia-carolinae" asset catalog image.
    static var photoNeoregeliaCarolinae: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNeoregeliaCarolinae)
#else
        .init()
#endif
    }

    /// The "photo-nepenthes-alata" asset catalog image.
    static var photoNepenthesAlata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNepenthesAlata)
#else
        .init()
#endif
    }

    /// The "photo-nepenthes-rajah" asset catalog image.
    static var photoNepenthesRajah: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNepenthesRajah)
#else
        .init()
#endif
    }

    /// The "photo-nepeta-cataria" asset catalog image.
    static var photoNepetaCataria: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNepetaCataria)
#else
        .init()
#endif
    }

    /// The "photo-nephrolepis-exaltata" asset catalog image.
    static var photoNephrolepisExaltata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNephrolepisExaltata)
#else
        .init()
#endif
    }

    /// The "photo-nerium-oleander" asset catalog image.
    static var photoNeriumOleander: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNeriumOleander)
#else
        .init()
#endif
    }

    /// The "photo-nerve-plant" asset catalog image.
    static var photoNervePlant: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNervePlant)
#else
        .init()
#endif
    }

    /// The "photo-nyctanthes-arbor-tristis" asset catalog image.
    static var photoNyctanthesArborTristis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNyctanthesArborTristis)
#else
        .init()
#endif
    }

    /// The "photo-nymphaea-alba" asset catalog image.
    static var photoNymphaeaAlba: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNymphaeaAlba)
#else
        .init()
#endif
    }

    /// The "photo-nymphaea-caerulea" asset catalog image.
    static var photoNymphaeaCaerulea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNymphaeaCaerulea)
#else
        .init()
#endif
    }

    /// The "photo-nymphaea-nouchali" asset catalog image.
    static var photoNymphaeaNouchali: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoNymphaeaNouchali)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-americanum" asset catalog image.
    static var photoOcimumAmericanum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOcimumAmericanum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-basilicum" asset catalog image.
    static var photoOcimumBasilicum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOcimumBasilicum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-gratissimum" asset catalog image.
    static var photoOcimumGratissimum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOcimumGratissimum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-sanctum" asset catalog image.
    static var photoOcimumSanctum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOcimumSanctum)
#else
        .init()
#endif
    }

    /// The "photo-ocimum-tenuiflorum" asset catalog image.
    static var photoOcimumTenuiflorum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOcimumTenuiflorum)
#else
        .init()
#endif
    }

    /// The "photo-olea-europaea" asset catalog image.
    static var photoOleaEuropaea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOleaEuropaea)
#else
        .init()
#endif
    }

    /// The "photo-onion" asset catalog image.
    static var photoOnion: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOnion)
#else
        .init()
#endif
    }

    /// The "photo-opuntia-ficus-indica" asset catalog image.
    static var photoOpuntiaFicusIndica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOpuntiaFicusIndica)
#else
        .init()
#endif
    }

    /// The "photo-opuntia-microdasys" asset catalog image.
    static var photoOpuntiaMicrodasys: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOpuntiaMicrodasys)
#else
        .init()
#endif
    }

    /// The "photo-orchid" asset catalog image.
    static var photoOrchid: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOrchid)
#else
        .init()
#endif
    }

    /// The "photo-origanum-majorana" asset catalog image.
    static var photoOriganumMajorana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOriganumMajorana)
#else
        .init()
#endif
    }

    /// The "photo-origanum-vulgare" asset catalog image.
    static var photoOriganumVulgare: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOriganumVulgare)
#else
        .init()
#endif
    }

    /// The "photo-ornamental-grass" asset catalog image.
    static var photoOrnamentalGrass: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOrnamentalGrass)
#else
        .init()
#endif
    }

    /// The "photo-osteospermum-ecklonis" asset catalog image.
    static var photoOsteospermumEcklonis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOsteospermumEcklonis)
#else
        .init()
#endif
    }

    /// The "photo-oxalis-triangularis" asset catalog image.
    static var photoOxalisTriangularis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoOxalisTriangularis)
#else
        .init()
#endif
    }

    /// The "photo-paeonia-lactiflora" asset catalog image.
    static var photoPaeoniaLactiflora: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPaeoniaLactiflora)
#else
        .init()
#endif
    }

    /// The "photo-paeonia-officinalis" asset catalog image.
    static var photoPaeoniaOfficinalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPaeoniaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-paeonia-suffruticosa" asset catalog image.
    static var photoPaeoniaSuffruticosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPaeoniaSuffruticosa)
#else
        .init()
#endif
    }

    /// The "photo-pandanus-amaryllifolius" asset catalog image.
    static var photoPandanusAmaryllifolius: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPandanusAmaryllifolius)
#else
        .init()
#endif
    }

    /// The "photo-passiflora-edulis" asset catalog image.
    static var photoPassifloraEdulis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPassifloraEdulis)
#else
        .init()
#endif
    }

    /// The "photo-passion-flower" asset catalog image.
    static var photoPassionFlower: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPassionFlower)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium" asset catalog image.
    static var photoPelargonium: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPelargonium)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-grandiflorum" asset catalog image.
    static var photoPelargoniumGrandiflorum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPelargoniumGrandiflorum)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-graveolens" asset catalog image.
    static var photoPelargoniumGraveolens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPelargoniumGraveolens)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-peltatum" asset catalog image.
    static var photoPelargoniumPeltatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPelargoniumPeltatum)
#else
        .init()
#endif
    }

    /// The "photo-pelargonium-zonale" asset catalog image.
    static var photoPelargoniumZonale: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPelargoniumZonale)
#else
        .init()
#endif
    }

    /// The "photo-pellaea-rotundifolia" asset catalog image.
    static var photoPellaeaRotundifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPellaeaRotundifolia)
#else
        .init()
#endif
    }

    /// The "photo-pentas-lanceolata" asset catalog image.
    static var photoPentasLanceolata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPentasLanceolata)
#else
        .init()
#endif
    }

    /// The "photo-peperomia-argyreia" asset catalog image.
    static var photoPeperomiaArgyreia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPeperomiaArgyreia)
#else
        .init()
#endif
    }

    /// The "photo-peperomia-caperata" asset catalog image.
    static var photoPeperomiaCaperata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPeperomiaCaperata)
#else
        .init()
#endif
    }

    /// The "photo-peperomia-obtusifolia" asset catalog image.
    static var photoPeperomiaObtusifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPeperomiaObtusifolia)
#else
        .init()
#endif
    }

    /// The "photo-persea-americana" asset catalog image.
    static var photoPerseaAmericana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPerseaAmericana)
#else
        .init()
#endif
    }

    /// The "photo-petroselinum-crispum" asset catalog image.
    static var photoPetroselinumCrispum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPetroselinumCrispum)
#else
        .init()
#endif
    }

    /// The "photo-petunia" asset catalog image.
    static var photoPetunia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPetunia)
#else
        .init()
#endif
    }

    /// The "photo-petunia-axillaris" asset catalog image.
    static var photoPetuniaAxillaris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPetuniaAxillaris)
#else
        .init()
#endif
    }

    /// The "photo-petunia-integrifolia" asset catalog image.
    static var photoPetuniaIntegrifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPetuniaIntegrifolia)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-amabilis" asset catalog image.
    static var photoPhalaenopsisAmabilis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhalaenopsisAmabilis)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-equestris" asset catalog image.
    static var photoPhalaenopsisEquestris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhalaenopsisEquestris)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-hybrid" asset catalog image.
    static var photoPhalaenopsisHybrid: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhalaenopsisHybrid)
#else
        .init()
#endif
    }

    /// The "photo-phalaenopsis-schilleriana" asset catalog image.
    static var photoPhalaenopsisSchilleriana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhalaenopsisSchilleriana)
#else
        .init()
#endif
    }

    /// The "photo-phaseolus-vulgaris" asset catalog image.
    static var photoPhaseolusVulgaris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhaseolusVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-erubescens" asset catalog image.
    static var photoPhilodendronErubescens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhilodendronErubescens)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-gloriosum" asset catalog image.
    static var photoPhilodendronGloriosum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhilodendronGloriosum)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-hederaceum" asset catalog image.
    static var photoPhilodendronHederaceum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhilodendronHederaceum)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-melanochrysum" asset catalog image.
    static var photoPhilodendronMelanochrysum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhilodendronMelanochrysum)
#else
        .init()
#endif
    }

    /// The "photo-philodendron-verrucosum" asset catalog image.
    static var photoPhilodendronVerrucosum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhilodendronVerrucosum)
#else
        .init()
#endif
    }

    /// The "photo-phyllanthus-emblica" asset catalog image.
    static var photoPhyllanthusEmblica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhyllanthusEmblica)
#else
        .init()
#endif
    }

    /// The "photo-phyllostachys-aurea" asset catalog image.
    static var photoPhyllostachysAurea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPhyllostachysAurea)
#else
        .init()
#endif
    }

    /// The "photo-pilea-peperomioides" asset catalog image.
    static var photoPileaPeperomioides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPileaPeperomioides)
#else
        .init()
#endif
    }

    /// The "photo-piper-betle" asset catalog image.
    static var photoPiperBetle: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPiperBetle)
#else
        .init()
#endif
    }

    /// The "photo-pistia-stratiotes" asset catalog image.
    static var photoPistiaStratiotes: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPistiaStratiotes)
#else
        .init()
#endif
    }

    /// The "photo-pisum-sativum" asset catalog image.
    static var photoPisumSativum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPisumSativum)
#else
        .init()
#endif
    }

    /// The "photo-plantago-major" asset catalog image.
    static var photoPlantagoMajor: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlantagoMajor)
#else
        .init()
#endif
    }

    /// The "photo-platycerium-alcicorne" asset catalog image.
    static var photoPlatyceriumAlcicorne: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlatyceriumAlcicorne)
#else
        .init()
#endif
    }

    /// The "photo-platycerium-bifurcatum" asset catalog image.
    static var photoPlatyceriumBifurcatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlatyceriumBifurcatum)
#else
        .init()
#endif
    }

    /// The "photo-platycerium-superbum" asset catalog image.
    static var photoPlatyceriumSuperbum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlatyceriumSuperbum)
#else
        .init()
#endif
    }

    /// The "photo-platycladus-orientalis" asset catalog image.
    static var photoPlatycladusOrientalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlatycladusOrientalis)
#else
        .init()
#endif
    }

    /// The "photo-plectranthus-scutellarioides" asset catalog image.
    static var photoPlectranthusScutellarioides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlectranthusScutellarioides)
#else
        .init()
#endif
    }

    /// The "photo-plumbago" asset catalog image.
    static var photoPlumbago: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlumbago)
#else
        .init()
#endif
    }

    /// The "photo-plumeria-alba" asset catalog image.
    static var photoPlumeriaAlba: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlumeriaAlba)
#else
        .init()
#endif
    }

    /// The "photo-plumeria-obtusa" asset catalog image.
    static var photoPlumeriaObtusa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlumeriaObtusa)
#else
        .init()
#endif
    }

    /// The "photo-plumeria-rubra" asset catalog image.
    static var photoPlumeriaRubra: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPlumeriaRubra)
#else
        .init()
#endif
    }

    /// The "photo-poinsettia" asset catalog image.
    static var photoPoinsettia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPoinsettia)
#else
        .init()
#endif
    }

    /// The "photo-pontederia-crassipes" asset catalog image.
    static var photoPontederiaCrassipes: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPontederiaCrassipes)
#else
        .init()
#endif
    }

    /// The "photo-portulaca-grandiflora" asset catalog image.
    static var photoPortulacaGrandiflora: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPortulacaGrandiflora)
#else
        .init()
#endif
    }

    /// The "photo-portulaca-oleracea" asset catalog image.
    static var photoPortulacaOleracea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPortulacaOleracea)
#else
        .init()
#endif
    }

    /// The "photo-portulacaria-afra" asset catalog image.
    static var photoPortulacariaAfra: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPortulacariaAfra)
#else
        .init()
#endif
    }

    /// The "photo-prunella-vulgaris" asset catalog image.
    static var photoPrunellaVulgaris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPrunellaVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-prunus-armeniaca" asset catalog image.
    static var photoPrunusArmeniaca: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPrunusArmeniaca)
#else
        .init()
#endif
    }

    /// The "photo-prunus-campanulata" asset catalog image.
    static var photoPrunusCampanulata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPrunusCampanulata)
#else
        .init()
#endif
    }

    /// The "photo-prunus-domestica" asset catalog image.
    static var photoPrunusDomestica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPrunusDomestica)
#else
        .init()
#endif
    }

    /// The "photo-prunus-persica" asset catalog image.
    static var photoPrunusPersica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPrunusPersica)
#else
        .init()
#endif
    }

    /// The "photo-prunus-serrulata" asset catalog image.
    static var photoPrunusSerrulata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPrunusSerrulata)
#else
        .init()
#endif
    }

    /// The "photo-prunus-yedoensis" asset catalog image.
    static var photoPrunusYedoensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPrunusYedoensis)
#else
        .init()
#endif
    }

    /// The "photo-psidium-guajava" asset catalog image.
    static var photoPsidiumGuajava: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPsidiumGuajava)
#else
        .init()
#endif
    }

    /// The "photo-punica-granatum" asset catalog image.
    static var photoPunicaGranatum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPunicaGranatum)
#else
        .init()
#endif
    }

    /// The "photo-purple-shamrock" asset catalog image.
    static var photoPurpleShamrock: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPurpleShamrock)
#else
        .init()
#endif
    }

    /// The "photo-pyrus-communis" asset catalog image.
    static var photoPyrusCommunis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoPyrusCommunis)
#else
        .init()
#endif
    }

    /// The "photo-raphanus-sativus" asset catalog image.
    static var photoRaphanusSativus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRaphanusSativus)
#else
        .init()
#endif
    }

    /// The "photo-rhaphidophora-tetrasperma" asset catalog image.
    static var photoRhaphidophoraTetrasperma: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhaphidophoraTetrasperma)
#else
        .init()
#endif
    }

    /// The "photo-rhapis-excelsa" asset catalog image.
    static var photoRhapisExcelsa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhapisExcelsa)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-arboreum" asset catalog image.
    static var photoRhododendronArboreum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhododendronArboreum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-indicum" asset catalog image.
    static var photoRhododendronIndicum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhododendronIndicum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-luteum" asset catalog image.
    static var photoRhododendronLuteum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhododendronLuteum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-molle" asset catalog image.
    static var photoRhododendronMolle: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhododendronMolle)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-ponticum" asset catalog image.
    static var photoRhododendronPonticum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhododendronPonticum)
#else
        .init()
#endif
    }

    /// The "photo-rhododendron-simsii" asset catalog image.
    static var photoRhododendronSimsii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRhododendronSimsii)
#else
        .init()
#endif
    }

    /// The "photo-rosa-banksiae" asset catalog image.
    static var photoRosaBanksiae: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRosaBanksiae)
#else
        .init()
#endif
    }

    /// The "photo-rosa-canina" asset catalog image.
    static var photoRosaCanina: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRosaCanina)
#else
        .init()
#endif
    }

    /// The "photo-rosa-chinensis" asset catalog image.
    static var photoRosaChinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRosaChinensis)
#else
        .init()
#endif
    }

    /// The "photo-rosa-damascena" asset catalog image.
    static var photoRosaDamascena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRosaDamascena)
#else
        .init()
#endif
    }

    /// The "photo-rosa-gallica" asset catalog image.
    static var photoRosaGallica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRosaGallica)
#else
        .init()
#endif
    }

    /// The "photo-rosa-multiflora" asset catalog image.
    static var photoRosaMultiflora: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRosaMultiflora)
#else
        .init()
#endif
    }

    /// The "photo-rosa-rugosa" asset catalog image.
    static var photoRosaRugosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRosaRugosa)
#else
        .init()
#endif
    }

    /// The "photo-rose" asset catalog image.
    static var photoRose: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRose)
#else
        .init()
#endif
    }

    /// The "photo-rubus-fruticosus" asset catalog image.
    static var photoRubusFruticosus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRubusFruticosus)
#else
        .init()
#endif
    }

    /// The "photo-rubus-idaeus" asset catalog image.
    static var photoRubusIdaeus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRubusIdaeus)
#else
        .init()
#endif
    }

    /// The "photo-rubus-ulmifolius" asset catalog image.
    static var photoRubusUlmifolius: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRubusUlmifolius)
#else
        .init()
#endif
    }

    /// The "photo-ruellia" asset catalog image.
    static var photoRuellia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoRuellia)
#else
        .init()
#endif
    }

    /// The "photo-sago-palm" asset catalog image.
    static var photoSagoPalm: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSagoPalm)
#else
        .init()
#endif
    }

    /// The "photo-salix-babylonica" asset catalog image.
    static var photoSalixBabylonica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSalixBabylonica)
#else
        .init()
#endif
    }

    /// The "photo-salvia-farinacea" asset catalog image.
    static var photoSalviaFarinacea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSalviaFarinacea)
#else
        .init()
#endif
    }

    /// The "photo-salvia-hispanica" asset catalog image.
    static var photoSalviaHispanica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSalviaHispanica)
#else
        .init()
#endif
    }

    /// The "photo-salvia-nemorosa" asset catalog image.
    static var photoSalviaNemorosa: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSalviaNemorosa)
#else
        .init()
#endif
    }

    /// The "photo-salvia-officinalis" asset catalog image.
    static var photoSalviaOfficinalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSalviaOfficinalis)
#else
        .init()
#endif
    }

    /// The "photo-salvia-rosmarinus" asset catalog image.
    static var photoSalviaRosmarinus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSalviaRosmarinus)
#else
        .init()
#endif
    }

    /// The "photo-salvia-splendens" asset catalog image.
    static var photoSalviaSplendens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSalviaSplendens)
#else
        .init()
#endif
    }

    /// The "photo-santalum-album" asset catalog image.
    static var photoSantalumAlbum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSantalumAlbum)
#else
        .init()
#endif
    }

    /// The "photo-sarracenia-purpurea" asset catalog image.
    static var photoSarraceniaPurpurea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSarraceniaPurpurea)
#else
        .init()
#endif
    }

    /// The "photo-schefflera-arboricola" asset catalog image.
    static var photoScheffleraArboricola: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoScheffleraArboricola)
#else
        .init()
#endif
    }

    /// The "photo-schlumbergera-russelliana" asset catalog image.
    static var photoSchlumbergeraRusselliana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSchlumbergeraRusselliana)
#else
        .init()
#endif
    }

    /// The "photo-schlumbergera-truncata" asset catalog image.
    static var photoSchlumbergeraTruncata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSchlumbergeraTruncata)
#else
        .init()
#endif
    }

    /// The "photo-sedum" asset catalog image.
    static var photoSedum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSedum)
#else
        .init()
#endif
    }

    /// The "photo-sedum-acre" asset catalog image.
    static var photoSedumAcre: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSedumAcre)
#else
        .init()
#endif
    }

    /// The "photo-sedum-adolphi" asset catalog image.
    static var photoSedumAdolphi: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSedumAdolphi)
#else
        .init()
#endif
    }

    /// The "photo-sedum-album" asset catalog image.
    static var photoSedumAlbum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSedumAlbum)
#else
        .init()
#endif
    }

    /// The "photo-sedum-morganianum" asset catalog image.
    static var photoSedumMorganianum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSedumMorganianum)
#else
        .init()
#endif
    }

    /// The "photo-sedum-rubrotinctum" asset catalog image.
    static var photoSedumRubrotinctum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSedumRubrotinctum)
#else
        .init()
#endif
    }

    /// The "photo-selenicereus-costaricensis" asset catalog image.
    static var photoSelenicereusCostaricensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSelenicereusCostaricensis)
#else
        .init()
#endif
    }

    /// The "photo-selenicereus-undatus" asset catalog image.
    static var photoSelenicereusUndatus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSelenicereusUndatus)
#else
        .init()
#endif
    }

    /// The "photo-shatavari" asset catalog image.
    static var photoShatavari: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoShatavari)
#else
        .init()
#endif
    }

    /// The "photo-solanum-lycopersicum" asset catalog image.
    static var photoSolanumLycopersicum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSolanumLycopersicum)
#else
        .init()
#endif
    }

    /// The "photo-solanum-melongena" asset catalog image.
    static var photoSolanumMelongena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSolanumMelongena)
#else
        .init()
#endif
    }

    /// The "photo-solanum-tuberosum" asset catalog image.
    static var photoSolanumTuberosum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSolanumTuberosum)
#else
        .init()
#endif
    }

    /// The "photo-spathiphyllum-floribundum" asset catalog image.
    static var photoSpathiphyllumFloribundum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSpathiphyllumFloribundum)
#else
        .init()
#endif
    }

    /// The "photo-spathiphyllum-wallisii" asset catalog image.
    static var photoSpathiphyllumWallisii: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSpathiphyllumWallisii)
#else
        .init()
#endif
    }

    /// The "photo-spinacia-oleracea" asset catalog image.
    static var photoSpinaciaOleracea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSpinaciaOleracea)
#else
        .init()
#endif
    }

    /// The "photo-stevia-rebaudiana" asset catalog image.
    static var photoSteviaRebaudiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSteviaRebaudiana)
#else
        .init()
#endif
    }

    /// The "photo-strelitzia-nicolai" asset catalog image.
    static var photoStrelitziaNicolai: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoStrelitziaNicolai)
#else
        .init()
#endif
    }

    /// The "photo-strelitzia-reginae" asset catalog image.
    static var photoStrelitziaReginae: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoStrelitziaReginae)
#else
        .init()
#endif
    }

    /// The "photo-streptocarpus-ionanthus" asset catalog image.
    static var photoStreptocarpusIonanthus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoStreptocarpusIonanthus)
#else
        .init()
#endif
    }

    /// The "photo-stromanthe-sanguinea" asset catalog image.
    static var photoStromantheSanguinea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoStromantheSanguinea)
#else
        .init()
#endif
    }

    /// The "photo-succulents" asset catalog image.
    static var photoSucculents: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSucculents)
#else
        .init()
#endif
    }

    /// The "photo-sunflower" asset catalog image.
    static var photoSunflower: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSunflower)
#else
        .init()
#endif
    }

    /// The "photo-sweet-potato-vine" asset catalog image.
    static var photoSweetPotatoVine: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSweetPotatoVine)
#else
        .init()
#endif
    }

    /// The "photo-symphytum-officinale" asset catalog image.
    static var photoSymphytumOfficinale: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSymphytumOfficinale)
#else
        .init()
#endif
    }

    /// The "photo-syngonium-podophyllum" asset catalog image.
    static var photoSyngoniumPodophyllum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSyngoniumPodophyllum)
#else
        .init()
#endif
    }

    /// The "photo-syzygium-cumini" asset catalog image.
    static var photoSyzygiumCumini: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoSyzygiumCumini)
#else
        .init()
#endif
    }

    /// The "photo-tagetes-erecta" asset catalog image.
    static var photoTagetesErecta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTagetesErecta)
#else
        .init()
#endif
    }

    /// The "photo-tagetes-patula" asset catalog image.
    static var photoTagetesPatula: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTagetesPatula)
#else
        .init()
#endif
    }

    /// The "photo-tagetes-tenuifolia" asset catalog image.
    static var photoTagetesTenuifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTagetesTenuifolia)
#else
        .init()
#endif
    }

    /// The "photo-thaumatophyllum-bipinnatifidum" asset catalog image.
    static var photoThaumatophyllumBipinnatifidum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoThaumatophyllumBipinnatifidum)
#else
        .init()
#endif
    }

    /// The "photo-thuja-occidentalis" asset catalog image.
    static var photoThujaOccidentalis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoThujaOccidentalis)
#else
        .init()
#endif
    }

    /// The "photo-thuja-plicata" asset catalog image.
    static var photoThujaPlicata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoThujaPlicata)
#else
        .init()
#endif
    }

    /// The "photo-thymus-citriodorus" asset catalog image.
    static var photoThymusCitriodorus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoThymusCitriodorus)
#else
        .init()
#endif
    }

    /// The "photo-thymus-praecox" asset catalog image.
    static var photoThymusPraecox: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoThymusPraecox)
#else
        .init()
#endif
    }

    /// The "photo-thymus-vulgaris" asset catalog image.
    static var photoThymusVulgaris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoThymusVulgaris)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-aeranthos" asset catalog image.
    static var photoTillandsiaAeranthos: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTillandsiaAeranthos)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-cyanea" asset catalog image.
    static var photoTillandsiaCyanea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTillandsiaCyanea)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-ionantha" asset catalog image.
    static var photoTillandsiaIonantha: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTillandsiaIonantha)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-usneoides" asset catalog image.
    static var photoTillandsiaUsneoides: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTillandsiaUsneoides)
#else
        .init()
#endif
    }

    /// The "photo-tillandsia-xerographica" asset catalog image.
    static var photoTillandsiaXerographica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTillandsiaXerographica)
#else
        .init()
#endif
    }

    /// The "photo-tinospora-cordifolia" asset catalog image.
    static var photoTinosporaCordifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTinosporaCordifolia)
#else
        .init()
#endif
    }

    /// The "photo-tomato" asset catalog image.
    static var photoTomato: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTomato)
#else
        .init()
#endif
    }

    /// The "photo-torenia" asset catalog image.
    static var photoTorenia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTorenia)
#else
        .init()
#endif
    }

    /// The "photo-trachyspermum-ammi" asset catalog image.
    static var photoTrachyspermumAmmi: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTrachyspermumAmmi)
#else
        .init()
#endif
    }

    /// The "photo-tradescantia-zebrina" asset catalog image.
    static var photoTradescantiaZebrina: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTradescantiaZebrina)
#else
        .init()
#endif
    }

    /// The "photo-trifolium-pratense" asset catalog image.
    static var photoTrifoliumPratense: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTrifoliumPratense)
#else
        .init()
#endif
    }

    /// The "photo-trifolium-repens" asset catalog image.
    static var photoTrifoliumRepens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTrifoliumRepens)
#else
        .init()
#endif
    }

    /// The "photo-trigonella-foenum-graecum" asset catalog image.
    static var photoTrigonellaFoenumGraecum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTrigonellaFoenumGraecum)
#else
        .init()
#endif
    }

    /// The "photo-tropaeolum-majus" asset catalog image.
    static var photoTropaeolumMajus: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTropaeolumMajus)
#else
        .init()
#endif
    }

    /// The "photo-tulipa-clusiana" asset catalog image.
    static var photoTulipaClusiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTulipaClusiana)
#else
        .init()
#endif
    }

    /// The "photo-tulipa-gesneriana" asset catalog image.
    static var photoTulipaGesneriana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTulipaGesneriana)
#else
        .init()
#endif
    }

    /// The "photo-tulipa-sylvestris" asset catalog image.
    static var photoTulipaSylvestris: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTulipaSylvestris)
#else
        .init()
#endif
    }

    /// The "photo-typha-angustifolia" asset catalog image.
    static var photoTyphaAngustifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTyphaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-typha-latifolia" asset catalog image.
    static var photoTyphaLatifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoTyphaLatifolia)
#else
        .init()
#endif
    }

    /// The "photo-vaccinium-corymbosum" asset catalog image.
    static var photoVacciniumCorymbosum: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVacciniumCorymbosum)
#else
        .init()
#endif
    }

    /// The "photo-vanda-coerulea" asset catalog image.
    static var photoVandaCoerulea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVandaCoerulea)
#else
        .init()
#endif
    }

    /// The "photo-verbena" asset catalog image.
    static var photoVerbena: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVerbena)
#else
        .init()
#endif
    }

    /// The "photo-vigna-radiata" asset catalog image.
    static var photoVignaRadiata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVignaRadiata)
#else
        .init()
#endif
    }

    /// The "photo-vigna-unguiculata" asset catalog image.
    static var photoVignaUnguiculata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVignaUnguiculata)
#else
        .init()
#endif
    }

    /// The "photo-vinca-major" asset catalog image.
    static var photoVincaMajor: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVincaMajor)
#else
        .init()
#endif
    }

    /// The "photo-vinca-minor" asset catalog image.
    static var photoVincaMinor: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVincaMinor)
#else
        .init()
#endif
    }

    /// The "photo-viola" asset catalog image.
    static var photoViola: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoViola)
#else
        .init()
#endif
    }

    /// The "photo-viola-cornuta" asset catalog image.
    static var photoViolaCornuta: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoViolaCornuta)
#else
        .init()
#endif
    }

    /// The "photo-viola-odorata" asset catalog image.
    static var photoViolaOdorata: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoViolaOdorata)
#else
        .init()
#endif
    }

    /// The "photo-viola-tricolor" asset catalog image.
    static var photoViolaTricolor: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoViolaTricolor)
#else
        .init()
#endif
    }

    /// The "photo-viola-wittrockiana" asset catalog image.
    static var photoViolaWittrockiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoViolaWittrockiana)
#else
        .init()
#endif
    }

    /// The "photo-vitis-vinifera" asset catalog image.
    static var photoVitisVinifera: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVitisVinifera)
#else
        .init()
#endif
    }

    /// The "photo-vriesea-splendens" asset catalog image.
    static var photoVrieseaSplendens: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoVrieseaSplendens)
#else
        .init()
#endif
    }

    /// The "photo-wheatgrass" asset catalog image.
    static var photoWheatgrass: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoWheatgrass)
#else
        .init()
#endif
    }

    /// The "photo-wisteria-floribunda" asset catalog image.
    static var photoWisteriaFloribunda: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoWisteriaFloribunda)
#else
        .init()
#endif
    }

    /// The "photo-wisteria-sinensis" asset catalog image.
    static var photoWisteriaSinensis: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoWisteriaSinensis)
#else
        .init()
#endif
    }

    /// The "photo-withania-somnifera" asset catalog image.
    static var photoWithaniaSomnifera: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoWithaniaSomnifera)
#else
        .init()
#endif
    }

    /// The "photo-yucca-elephantipes" asset catalog image.
    static var photoYuccaElephantipes: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoYuccaElephantipes)
#else
        .init()
#endif
    }

    /// The "photo-zamia-furfuracea" asset catalog image.
    static var photoZamiaFurfuracea: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZamiaFurfuracea)
#else
        .init()
#endif
    }

    /// The "photo-zamioculcas-zamiifolia" asset catalog image.
    static var photoZamioculcasZamiifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZamioculcasZamiifolia)
#else
        .init()
#endif
    }

    /// The "photo-zea-mays" asset catalog image.
    static var photoZeaMays: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZeaMays)
#else
        .init()
#endif
    }

    /// The "photo-zingiber-officinale" asset catalog image.
    static var photoZingiberOfficinale: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZingiberOfficinale)
#else
        .init()
#endif
    }

    /// The "photo-zinnia-angustifolia" asset catalog image.
    static var photoZinniaAngustifolia: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZinniaAngustifolia)
#else
        .init()
#endif
    }

    /// The "photo-zinnia-elegans" asset catalog image.
    static var photoZinniaElegans: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZinniaElegans)
#else
        .init()
#endif
    }

    /// The "photo-zinnia-peruviana" asset catalog image.
    static var photoZinniaPeruviana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZinniaPeruviana)
#else
        .init()
#endif
    }

    /// The "photo-ziziphus-jujuba" asset catalog image.
    static var photoZiziphusJujuba: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZiziphusJujuba)
#else
        .init()
#endif
    }

    /// The "photo-ziziphus-mauritiana" asset catalog image.
    static var photoZiziphusMauritiana: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZiziphusMauritiana)
#else
        .init()
#endif
    }

    /// The "photo-zoysia-japonica" asset catalog image.
    static var photoZoysiaJaponica: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZoysiaJaponica)
#else
        .init()
#endif
    }

    /// The "photo-zoysia-matrella" asset catalog image.
    static var photoZoysiaMatrella: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .photoZoysiaMatrella)
#else
        .init()
#endif
    }

    /// The "plant-aloeVera-affected" asset catalog image.
    static var plantAloeVeraAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantAloeVeraAffected)
#else
        .init()
#endif
    }

    /// The "plant-aloeVera-healthy" asset catalog image.
    static var plantAloeVeraHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantAloeVeraHealthy)
#else
        .init()
#endif
    }

    /// The "plant-aloeVera-recovering" asset catalog image.
    static var plantAloeVeraRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantAloeVeraRecovering)
#else
        .init()
#endif
    }

    /// The "plant-fern-affected" asset catalog image.
    static var plantFernAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantFernAffected)
#else
        .init()
#endif
    }

    /// The "plant-fern-healthy" asset catalog image.
    static var plantFernHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantFernHealthy)
#else
        .init()
#endif
    }

    /// The "plant-fern-recovering" asset catalog image.
    static var plantFernRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantFernRecovering)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-affected" asset catalog image.
    static var plantMoneyPlantAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantMoneyPlantAffected)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-healthy" asset catalog image.
    static var plantMoneyPlantHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantMoneyPlantHealthy)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-pot" asset catalog image.
    static var plantMoneyPlantPot: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantMoneyPlantPot)
#else
        .init()
#endif
    }

    /// The "plant-moneyPlant-recovering" asset catalog image.
    static var plantMoneyPlantRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantMoneyPlantRecovering)
#else
        .init()
#endif
    }

    /// The "plant-peaceLily-affected" asset catalog image.
    static var plantPeaceLilyAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantPeaceLilyAffected)
#else
        .init()
#endif
    }

    /// The "plant-peaceLily-healthy" asset catalog image.
    static var plantPeaceLilyHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantPeaceLilyHealthy)
#else
        .init()
#endif
    }

    /// The "plant-peaceLily-recovering" asset catalog image.
    static var plantPeaceLilyRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantPeaceLilyRecovering)
#else
        .init()
#endif
    }

    /// The "plant-snakePlant-affected" asset catalog image.
    static var plantSnakePlantAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantSnakePlantAffected)
#else
        .init()
#endif
    }

    /// The "plant-snakePlant-healthy" asset catalog image.
    static var plantSnakePlantHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantSnakePlantHealthy)
#else
        .init()
#endif
    }

    /// The "plant-snakePlant-recovering" asset catalog image.
    static var plantSnakePlantRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantSnakePlantRecovering)
#else
        .init()
#endif
    }

    /// The "plant-tomato-affected" asset catalog image.
    static var plantTomatoAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantTomatoAffected)
#else
        .init()
#endif
    }

    /// The "plant-tomato-healthy" asset catalog image.
    static var plantTomatoHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantTomatoHealthy)
#else
        .init()
#endif
    }

    /// The "plant-tomato-recovering" asset catalog image.
    static var plantTomatoRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantTomatoRecovering)
#else
        .init()
#endif
    }

    /// The "plant-tulsi-affected" asset catalog image.
    static var plantTulsiAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantTulsiAffected)
#else
        .init()
#endif
    }

    /// The "plant-tulsi-healthy" asset catalog image.
    static var plantTulsiHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantTulsiHealthy)
#else
        .init()
#endif
    }

    /// The "plant-tulsi-recovering" asset catalog image.
    static var plantTulsiRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .plantTulsiRecovering)
#else
        .init()
#endif
    }

    /// The "pot-peaceLily-affected" asset catalog image.
    static var potPeaceLilyAffected: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .potPeaceLilyAffected)
#else
        .init()
#endif
    }

    /// The "pot-peaceLily-healthy" asset catalog image.
    static var potPeaceLilyHealthy: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .potPeaceLilyHealthy)
#else
        .init()
#endif
    }

    /// The "pot-peaceLily-recovering" asset catalog image.
    static var potPeaceLilyRecovering: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .potPeaceLilyRecovering)
#else
        .init()
#endif
    }

    /// The "scrap-carrot" asset catalog image.
    static var scrapCarrot: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .scrapCarrot)
#else
        .init()
#endif
    }

    /// The "scrap-leaf" asset catalog image.
    static var scrapLeaf: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .scrapLeaf)
#else
        .init()
#endif
    }

    /// The "scrap-peel" asset catalog image.
    static var scrapPeel: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .scrapPeel)
#else
        .init()
#endif
    }

    /// The "scrap-shell" asset catalog image.
    static var scrapShell: UIKit.UIImage {
#if !os(watchOS)
        .init(resource: .scrapShell)
#else
        .init()
#endif
    }

}
#endif

// MARK: - Thinnable Asset Support -

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ColorResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if AppKit.NSColor(named: NSColor.Name(thinnableName), bundle: bundle) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIColor(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIColor {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
extension SwiftUI.ShapeStyle where Self == SwiftUI.Color {

    private init?(thinnableResource: DeveloperToolsSupport.ColorResource?) {
        if let resource = thinnableResource {
            self.init(resource)
        } else {
            return nil
        }
    }

}
#endif

@available(iOS 17.0, macOS 14.0, tvOS 17.0, watchOS 10.0, *)
@available(watchOS, unavailable)
extension DeveloperToolsSupport.ImageResource {

    private init?(thinnableName: Swift.String, bundle: Foundation.Bundle) {
#if canImport(AppKit) && os(macOS)
        if bundle.image(forResource: NSImage.Name(thinnableName)) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#elseif canImport(UIKit) && !os(watchOS)
        if UIKit.UIImage(named: thinnableName, in: bundle, compatibleWith: nil) != nil {
            self.init(name: thinnableName, bundle: bundle)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}

#if canImport(AppKit)
@available(macOS 14.0, *)
@available(macCatalyst, unavailable)
extension AppKit.NSImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !targetEnvironment(macCatalyst)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

#if canImport(UIKit)
@available(iOS 17.0, tvOS 17.0, *)
@available(watchOS, unavailable)
extension UIKit.UIImage {

    private convenience init?(thinnableResource: DeveloperToolsSupport.ImageResource?) {
#if !os(watchOS)
        if let resource = thinnableResource {
            self.init(resource: resource)
        } else {
            return nil
        }
#else
        return nil
#endif
    }

}
#endif

