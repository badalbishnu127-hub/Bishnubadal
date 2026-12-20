"""
DS ML Lab — Cloud backend (bhavishya ko lagi)
=============================================
Phone ma chalna garo thulo model, ra AI (LLM) explanation yaha chalchha.

Local ma chalaune:
    pip install -r requirements.txt
    uvicorn main:app --host 0.0.0.0 --port 8000

Deploy: Render / Railway / Google Cloud Run (Dockerfile diyeko chha).
Ani app ko Settings ma server URL halnus.

Naya model thapna: MODELS dict ma ek line thapnus.
"""
import os

import numpy as np
import pandas as pd
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from sklearn.ensemble import (GradientBoostingClassifier,
                              GradientBoostingRegressor,
                              RandomForestClassifier, RandomForestRegressor)
from sklearn.impute import SimpleImputer
from sklearn.metrics import accuracy_score, mean_absolute_error, r2_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline

app = FastAPI(title="DS ML Lab backend", version="1.0")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"],
                   allow_headers=["*"])

MODELS = {
    "random_forest": (RandomForestRegressor, RandomForestClassifier),
    "gradient_boosting": (GradientBoostingRegressor, GradientBoostingClassifier),
    # "xgboost": (XGBRegressor, XGBClassifier),   # pip install xgboost
}


class TrainRequest(BaseModel):
    columns: list[str]
    rows: list[list[float | None]]
    target: str
    test_size: float = 0.2
    model: str = "random_forest"


@app.get("/")
def health():
    return {"status": "ok", "models": list(MODELS)}


@app.post("/train")
def train(req: TrainRequest):
    df = pd.DataFrame(req.rows, columns=req.columns).dropna(subset=[req.target])
    if len(df) < 10:
        raise HTTPException(400, "Kamti ma 10 row chahinchha")
    X, y = df.drop(columns=[req.target]), df[req.target]
    is_class = y.nunique() <= 10 and np.allclose(y, y.round())
    reg_cls, clf_cls = MODELS.get(req.model, MODELS["random_forest"])
    est = clf_cls(random_state=0) if is_class else reg_cls(random_state=0)
    pipe = Pipeline([("impute", SimpleImputer(strategy="median")), ("model", est)])
    X_tr, X_te, y_tr, y_te = train_test_split(
        X, y, test_size=req.test_size, random_state=42,
        stratify=y if is_class else None)
    pipe.fit(X_tr, y_tr)
    pred = pipe.predict(X_te)
    imp = dict(zip(X.columns, np.round(est.feature_importances_, 3).tolist()))
    out = {"model": req.model, "task": "classification" if is_class else "regression",
           "feature_importance": dict(sorted(imp.items(), key=lambda kv: -kv[1]))}
    if is_class:
        out["accuracy_test"] = round(accuracy_score(y_te, pred), 3)
        out["accuracy_train"] = round(accuracy_score(y_tr, pipe.predict(X_tr)), 3)
    else:
        out["r2_test"] = round(r2_score(y_te, pred), 3)
        out["r2_train"] = round(r2_score(y_tr, pipe.predict(X_tr)), 3)
        out["mae"] = round(mean_absolute_error(y_te, pred), 3)
    return out


class ExplainRequest(BaseModel):
    question: str
    summary: dict = {}


@app.post("/explain")
def explain(req: ExplainRequest):
    """LLM le result lai sajilo Nepali ma bujhauchha.
    ANTHROPIC_API_KEY environment variable chahinchha."""
    key = os.getenv("ANTHROPIC_API_KEY")
    if not key:
        return {"answer": "AI explanation ko lagi server ma ANTHROPIC_API_KEY halnus."}
    import anthropic  # pip install anthropic
    client = anthropic.Anthropic(api_key=key)
    msg = client.messages.create(
        model=os.getenv("AI_MODEL", "claude-sonnet-5-5"),
        max_tokens=600,
        messages=[{"role": "user", "content":
                   f"Yo ML result lai sajilo romanized Nepali ma bujhau: {req.summary}\n"
                   f"Prashna: {req.question}"}],
    )
    return {"answer": msg.content[0].text}
