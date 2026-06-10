import yfinance as yf
import pandas as pd
import scipy.io as sio
import datetime
from tenacity import retry, stop_after_attempt, wait_exponential, retry_if_exception_type
import requests
import yfinance.shared
import urllib3
from requests.exceptions import Timeout as RequestsTimeout
from urllib3.exceptions import ReadTimeoutError
import socket

### === PARAMETRI COMUNI === ###
interval = "15m"
period = "5d" #5 giorni di attività di mercato settimanali (a meno di festivi)
K = 3

@retry(
    stop=stop_after_attempt(3),
    wait=wait_exponential(multiplier=1, min=2, max=10),
    retry=retry_if_exception_type((RequestsTimeout, ReadTimeoutError, socket.timeout, Exception))
)
def safe_download(ticker, interval, period):
    df = yf.download(ticker, interval=interval, period=period, progress=False)
    if df.empty or "Close" not in df.columns:
        raise ValueError(f"Nessun dato valido scaricato per {ticker}")
    return df

# === SEZIONE 1: AZIONI (S&P 100) === #  sono 100 ticker in quanto google e bershire hanno 1 classe azionaria
stock_tickers = [
    "MSFT", "AAPL", "NVDA", "AMZN", "GOOGL", "META", "BRK-B", "AVGO", "TSLA",
    "WMT", "JPM", "JNJ", "V", "XOM", "PG", "MA", "LLY", "HD", "CVX",
    "MRK", "PEP", "ABBV", "COST", "KO", "BAC", "MCD", "TMO", "NFLX", "ACN",
    "ADBE", "ABT", "DHR", "INTC", "TXN", "LIN", "PM", "AMGN", "MDT", "CRM",
    "ORCL", "NEE", "IBM", "NOW", "INTU", "QCOM", "UNP", "LOW", "NKE", "GE",
    "GS", "SBUX", "UPS", "RTX", "HON", "MS", "AMT", "BA", "CAT", "BLK",
    "CB", "SPGI", "CVS", "CI", "AXP", "LMT", "MO", "TGT", "ISRG", "USB",
    "BKNG", "ADI", "GILD", "ZTS", "EL", "SYK", "PGR", "C", "MDLZ", "SO",
    "AIG", "BDX", "FI", "SCHW", "FDX", "DUK", "ADP", "MMC", "EMR", "KHC",
    "EXC", "CHTR", "CL", "COF", "GM", "BK", "APA", "KMI", "WBA", "T", "BIIB"
]

stock_data = {}

for ticker in stock_tickers:
    print(f"[STOCK] Scarico {ticker}...")
    try:
        #df = yf.download(ticker, interval=interval, period=period, progress=False)
        df = safe_download(ticker, interval=interval, period=period) #, progress=False
        if df.empty or "Close" not in df.columns:
            print(f"⚠️ Nessun dato per {ticker}")
            continue
        df = df.reset_index()
        #df = df[df["Datetime"].dt.date < datetime.date.today()] ignora oggi
        unique_dates = sorted(df["Datetime"].dt.date.unique())
        
        if len(unique_dates) > K:
            valid_dates = unique_dates[:-K]
            df = df[df["Datetime"].dt.date.isin(valid_dates)]
        else:
            print(f"⚠️ Non ci sono abbastanza giorni per escludere gli ultimi {K}")
            continue
        
        df["Date"] = df["Datetime"].dt.date.astype(str)
        df["Time"] = df["Datetime"].dt.strftime("%H:%M")
        df = df[["Date", "Time", "Close"]]
        stock_data[ticker.replace("-", "_")] = {
            "Date": df["Date"].values,
            "Time": df["Time"].values,
            "Close": df["Close"].values
        }
    except Exception as e:
        print(f"❌ Errore {ticker}: {e}")

if stock_data:
    sio.savemat("stock_prices10_weekly.mat", {"stocks": stock_data}) ####il numero nel nome va cambiato ogni settimana
    print("✅ File 'stock_prices10_weekly.mat' salvato.") #### nel dubbio pure qui
else:
    print("❌ Nessun dato valido per azioni.")

# === SEZIONE 2: CRIPTOVALUTE (TOP 100 escluso stablecoin) === #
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
    "QKC-USD", "RAY-USD", "SXP-USD", "TOMO-USD", "UOS-USD",
]


crypto_tickers = [] #annullo la definizione precedente, tanto i dati crypto gli scarico col codice di binance scraper

crypto_data = {}

for ticker in crypto_tickers:
    print(f"[CRYPTO] Scarico {ticker}...")
    try:
        df = yf.download(ticker, interval=interval, period=period, progress=False)
        if df.empty or "Close" not in df.columns:
            print(f"⚠️ Nessun dato per {ticker}")
            continue
        df = df.reset_index()
        df["Date"] = df["Datetime"].dt.date.astype(str)
        df["Time"] = df["Datetime"].dt.strftime("%H:%M")
        df = df[["Date", "Time", "Close"]]
        crypto_data[ticker.replace("-", "_")] = {
            "Date": df["Date"].values,
            "Time": df["Time"].values,
            "Close": df["Close"].values
        }
    except Exception as e:
        print(f"❌ Errore {ticker}: {e}")

if crypto_data:
    sio.savemat("crypto_prices.mat", {"cryptos": crypto_data})
    print("✅ File 'crypto_prices.mat' salvato.")
else:
    print("❌ Nessun dato valido per criptovalute.")

#C:\Users\giuse\Desktop\.Universita\TESI\dataset\yfinancescraper.py