"""Pages for trusted contacts who received an SMS link (no app or login needed).
Access requires the per-contact random token in the link."""
import html
import secrets

from fastapi import APIRouter, Depends, HTTPException
from fastapi.responses import HTMLResponse

from ..emergency import acknowledge, map_link
from ..models import AlertStatus
from ..policies import policy_for
from ..store import Store, get_store

router = APIRouter(tags=["responder"])


def _check(store: Store, alert_id: str, token: str):
    alert = store.get_alert(alert_id)
    if alert is None or not any(secrets.compare_digest(d.ack_token, token)
                                for d in alert.deliveries):
        raise HTTPException(404, "not found")
    return alert


@router.get("/r/{alert_id}/{token}", response_class=HTMLResponse)
def responder_page(alert_id: str, token: str, store: Store = Depends(get_store)):
    alert = _check(store, alert_id, token)
    pol = policy_for(alert.country)
    last = alert.locations[-1] if alert.locations else None
    closed = alert.status in (AlertStatus.RESOLVED_SAFE, AlertStatus.CANCELLED)
    acc = f" (±{int(last.accuracy_m)} m)" if last and last.accuracy_m else ""
    batt = f" · Battery {last.battery_pct}%" if last and last.battery_pct is not None else ""
    updated = html.escape(last.at.strftime("%Y-%m-%d %H:%M UTC")) if last else "-"
    status = "SAFE / closed" if closed else html.escape(alert.status.value.upper())
    return f"""<!doctype html><html lang="ne"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>GPVC Alert</title>
<meta http-equiv="refresh" content="30">
<style>body{{font-family:system-ui,sans-serif;max-width:520px;margin:0 auto;padding:20px;background:#130a1f;color:#fff}}
a.b,button{{display:block;width:100%;padding:16px;margin:10px 0;border-radius:14px;border:0;font-size:18px;font-weight:700;text-align:center;text-decoration:none}}
.red{{background:#e5194d;color:#fff}}.g{{background:#22c55e;color:#04210f}}.o{{background:#2a1d3d;color:#fff}}
.card{{background:#21142f;border-radius:16px;padding:16px;margin:12px 0}}</style></head><body>
<h1>GPVC आपतकालीन सूचना</h1>
<div class="card"><b>Status:</b> {status}<br><b>Last location:</b> {updated}{acc}{batt}</div>
<a class="b o" href="{html.escape(map_link(last))}">📍 Open map / नक्सा हेर्नुहोस्</a>
<form method="post" action="/r/{html.escape(alert_id)}/{html.escape(token)}/ack">
<button class="g" type="submit">✅ I am responding / म सहयोग गर्दैछु</button></form>
<a class="b red" href="tel:{pol.police}">📞 Police {pol.police}</a>
<a class="b red" href="tel:{pol.women_helpline}">📞 Women Helpline {pol.women_helpline}</a>
<p style="opacity:.7">Call the police yourself if you believe she is in danger. GPVC does not call them automatically.</p>
</body></html>"""


@router.post("/r/{alert_id}/{token}/ack", response_class=HTMLResponse)
def responder_ack(alert_id: str, token: str, store: Store = Depends(get_store)):
    alert = _check(store, alert_id, token)
    name = acknowledge(store, alert, token)
    return f"""<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<body style="font-family:system-ui;padding:24px;background:#130a1f;color:#fff">
<h2>धन्यवाद {html.escape(name or '')}!</h2><p>She has been told you are responding.</p>
<a style="color:#f9a8d4" href="/r/{html.escape(alert_id)}/{html.escape(token)}">Back to live location</a></body>"""
