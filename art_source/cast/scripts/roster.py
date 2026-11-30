"""Gameplay role, export ID and sculpt recipe. Paths are shared by the atlas baker."""
ROSTER = {
    "keeper": ("CHR_LanternKeeper_01", "keeper"),
    "cartographer": ("CHR_Chartmaker_01", "cartographer"),
    "postwoman": ("CHR_PostRider_01", "postwoman"),
    "herbalist": ("CHR_HerbGatherer_01", "herbalist"),
    "ranger": ("CHR_ShoreWarden_01", "ranger"),
    "fisherman": ("CHR_InshoreFisher_01", "fisherman"),
    "hound": ("FAU_DuskHound_01", "hound"),
    "crab": ("FAU_BasaltCrab_01", "reefcrab"),
    "fin": ("FAU_ReefShark_01", "reefshark"),
    "lizard": ("FAU_EmberDrake_01", "emberdrake"),
    "elite": ("FAU_SaltGuardian_01", "guardian"),
    "boss": ("FAU_BeaconArchon_01", "archon"),
    "snow_prey": ("FAU_FrostPtarmigan_01", "ptarmigan"),
    "snow_champion": ("FAU_RimeRam_01", "ram"),
    "tide_prey": ("FAU_TidalCrab_01", "shorecrab"),
    "tide_champion": ("FAU_AnchorHermit_01", "hermit"),
    "volcano_prey": ("FAU_AshLizard_01", "rocklizard"),
    "volcano_champion": ("FAU_Stormhorn_01", "hornbeast"),
    "desert_prey": ("FAU_DuneHare_01", "hare"),
    "desert_champion": ("FAU_SandScorpion_01", "scorpion"),
    "lake_prey": ("FAU_LampTrout_01", "trout"),
    "lake_champion": ("FAU_EchoRay_01", "ray"),
    "forest_prey": ("FAU_SilverSable_01", "sable"),
    "forest_champion": ("FAU_CrownStag_01", "stag"),
}


def category(asset_id):
    return "cast/islanders" if asset_id.startswith("CHR_") else "cast/wildlife"
