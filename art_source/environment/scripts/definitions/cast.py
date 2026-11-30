"""Register cast production in the common Blender build entry point."""
from pathlib import Path
import sys
sys.path.insert(0, str(Path(__file__).resolve().parents[3] / "cast" / "scripts"))
from roster import ROSTER, category
import islanders
import wildlife

SPECIES = dict(ROSTER.values())
ASSETS = {asset: category(asset) for asset in SPECIES}


def build(asset_id):
    recipe = islanders if asset_id.startswith("CHR_") else wildlife
    recipe.build(SPECIES[asset_id])
