"""Settings for the pipeline. SERVER is the only value you normally change."""
from pathlib import Path

SERVER = r"DEEPU\SQLEXPRESS"     # the "Server name" you use in SSMS
DATABASE = "BankCampaign"

ROOT = Path(__file__).resolve().parents[1]
RAW_FILE = ROOT / "data" / "raw" / "bank-additional-full.csv"
PROCESSED_DIR = ROOT / "data" / "processed"
EXPECTED_ROWS = 41_188
FIRST_YEAR = 2008                 # the source is ordered by date, starting May 2008
