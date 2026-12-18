"""Country escalation policies. Numbers are verified from official sources.

Nepal sources (checked Dec 2026):
* Police 100, Women Helpline 1145, Child Helpline 1098, Missing Child 104,
  Ambulance 102 — Ncell emergency list (ncell.com.np) and National Women
  Commission (nwc.gov.np). 1145 is "Khabar Garaun", 24/7, toll free.

GPVC NEVER dials or messages police automatically. These numbers are only shown
to the user / suggested to contacts for a human decision.
"""
from dataclasses import dataclass, field


@dataclass(frozen=True)
class CountryPolicy:
    country: str
    police: str
    women_helpline: str | None
    ambulance: str | None
    child_helpline: str | None
    ack_timeout_seconds: int = 120
    max_escalation_level: int = 3
    auto_contact_authorities: bool = False  # always False — spec requirement
    sources: list[str] = field(default_factory=list)


POLICIES: dict[str, CountryPolicy] = {
    "NP": CountryPolicy(
        country="NP",
        police="100",
        women_helpline="1145",
        ambulance="102",
        child_helpline="1098",
        sources=[
            "https://www.ncell.com.np/en/individual/emergency-services-information",
            "https://nwc.gov.np/en",
        ],
    ),
}


def policy_for(country: str) -> CountryPolicy:
    return POLICIES.get(country.upper(), POLICIES["NP"])
