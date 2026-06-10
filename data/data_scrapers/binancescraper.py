import os
import requests
import zipfile
import pandas as pd
import scipy.io as sio
from io import BytesIO
from tqdm import tqdm
from itertools import product

# === CONFIGURAZIONE ===
crypto_tickers = [
    "BTC-USD", "ETH-USD", "BNB-USD", "SOL-USD", "XRP-USD", #sono 5 per riga per un totale di 100
    "DOGE-USD", "ADA-USD", "TRX-USD", "LINK-USD", "AVAX-USD",
    "DOT-USD", "MATIC-USD", "LTC-USD", "SHIB-USD", "BCH-USD",
    "LEO-USD", "XLM-USD", "ATOM-USD", "ETC-USD", "NEAR-USD",
    "HBAR-USD", "ICP-USD", "FIL-USD", "APT-USD", "VET-USD",
    "CRO-USD", "QNT-USD", "MKR-USD", "GRT-USD", "ALGO-USD",
    "EGLD-USD", "FTM-USD", "AAVE-USD", "THETA-USD", "SAND-USD",
    "AXS-USD", "XTZ-USD", "RUNE-USD", "KAVA-USD", "ZEC-USD",
    "CHZ-USD", "ENJ-USD", "BAT-USD", "ZIL-USD", "DASH-USD",
    "SNX-USD", "CRV-USD", "1INCH-USD", "COMP-USD", "YFI-USD",
    "UMA-USD", "BAL-USD", "REN-USD", "LRC-USD", "BNT-USD",
    "KNC-USD", "STORJ-USD", "CVC-USD", "SC-USD", "ZEN-USD",
    "NMR-USD", "OCEAN-USD", "ANKR-USD", "SKL-USD", "SUSHI-USD",
    "GNO-USD", "BAND-USD", "RSR-USD", "CKB-USD", "KSM-USD",
    "SRM-USD", "MANA-USD", "GALA-USD", "ILV-USD", "DYDX-USD",
    "ENS-USD", "LDO-USD", "IMX-USD", "RPL-USD", "FET-USD",
    "AGIX-USD", "GLM-USD", "API3-USD", "BICO-USD", "COTI-USD",
    "DENT-USD", "ELF-USD", "FLOKI-USD", "HNT-USD", "JASMY-USD",
    "KLAY-USD", "LIT-USD", "NKN-USD", "OXT-USD", "POND-USD",
    "QKC-USD", "RAY-USD", "SXP-USD", "TOMO-USD", "UOS-USD"
]
#crypto_tickers = ["BTC-USD"]
pairs = [ticker.replace("-USD", "EUR") for ticker in crypto_tickers] #questa riga per avere il prezzo in euro
pairs = [ticker.replace("-USD", "USDC") for ticker in crypto_tickers] #questa riga per avere il prezzo in USDC
pairs = [ticker.replace("-", "") for ticker in crypto_tickers] #questa riga per avere il prezzo in dollari
pairs = [ticker.replace("-USD", "USDT") for ticker in crypto_tickers] #questa riga per avere il prezzo in USDT
years = [str(y) for y in range(2024, 2026)]
months = [f"{m:02d}" for m in range(1, 13)]
year_months = [(y, m) for y, m in product(years, months) if ("2024","10") <= (y, m) <= ("2025","04")]
interval = "30m"

output_dir = "binance_data"
os.makedirs(output_dir, exist_ok=True)

crypto_data = {}

# === FUNZIONE DI CONTROLLO PER DEBUG ===
def contains_target_month(df, year, month):
    """Controlla se il DataFrame contiene righe con Datetime nel mese indicato"""
    if "Datetime" not in df.columns:
        return False

    target_year = int(year)
    target_month = int(month)

    mask = (df["Datetime"].dt.year == target_year) & (df["Datetime"].dt.month == target_month)
    return mask.any()

# === FUNZIONE PRINCIPALE ===
def download_and_process(pair, year, month):
    url = f"https://data.binance.vision/data/spot/monthly/klines/{pair}/{interval}/{pair}-{interval}-{year}-{month}.zip"
    print(f"📥 Scarico {url}")
    try:
        r = requests.get(url, timeout=30)
        if r.status_code != 200:
            print(f"⚠️ File non trovato: {url}")
            return None

        # Estrai il file CSV
        with zipfile.ZipFile(BytesIO(r.content)) as z:
            name = z.namelist()[0]
            #print("✅ [DEBUG 3] Nome file dentro lo ZIP:", name)
            with z.open(name) as f:
                df = pd.read_csv(f, header=None)
                #print(f"✅ [DEBUG 1] Righe CSV in {pair}-{year}-{month}: {len(df)}")
                #print("✅ [DEBUG 4] Prime righe grezze del CSV:")
                #print(df.head())

        # Assegna nomi alle colonne
        df.columns = ["OpenTime", "Open", "High", "Low", "Close", "Volume",
                      "CloseTime", "QuoteAssetVolume", "NumTrades",
                      "TakerBuyBase", "TakerBuyQuote", "Ignore"]

        # Usa CloseTime per data e ora
        # Determina il formato del timestamp in base all'ordine di grandezza
        # Correzione basata sull'anno: dal 2025 Binance usa microsecondi
        if int(year) >= 2025:
            df["CloseTime"] = df["CloseTime"] // 1_000  # da microsecondi a millisecondi
        df["Datetime"] = pd.to_datetime(df["CloseTime"], unit="ms", errors='coerce')
        #print("✅ [DEBUG 2] Prime 10 righe di CloseTime convertito:")
        #print(df["Datetime"].head(10))
        df = df.dropna(subset=["Datetime"])  # tiene solo righe con timestamp valido

        if df.empty:
            print(f"⚠️ Nessuna riga valida per {year}-{month} in {pair}")
            return None

        # Estrai data e ora in formato leggibile
        df["Date"] = df["Datetime"].dt.date.astype(str)
        df["Time"] = df["Datetime"].dt.strftime("%H:%M")

        # Output finale
        df = df[["Date", "Time", "Close"]]
        return df

    except Exception as e:
        print(f"❌ Errore durante il download/parsing: {e}")
        return None

# === ESECUZIONE ===
for pair in tqdm(pairs):
    all_dfs = []
    for year, month in year_months:
        df = download_and_process(pair, year, month)
        if df is not None and not df.empty:
            all_dfs.append(df)


    if all_dfs:
        full_df = pd.concat(all_dfs).reset_index(drop=True)
        crypto_data[pair] = {
            "Date": full_df["Date"].values,
            "Time": full_df["Time"].values,
            "Close": full_df["Close"].values
        }

# === SALVATAGGIO ===
if crypto_data:
    sio.savemat("crypto.mat", {"crypto": crypto_data})
    print("✅ File .mat salvato: crypto.mat")
else:
    print("❌ Nessun dato disponibile.")
