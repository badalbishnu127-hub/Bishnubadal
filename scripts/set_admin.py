#!/usr/bin/env python3
"""Give a Firebase user the admin role (custom claim role=admin).

Usage: GPVC_FIREBASE_CREDENTIALS=/path/sa.json python3 scripts/set_admin.py admin@example.com
"""
import os
import sys

import firebase_admin
from firebase_admin import auth, credentials

if len(sys.argv) != 2:
    sys.exit(__doc__)
firebase_admin.initialize_app(credentials.Certificate(os.environ["GPVC_FIREBASE_CREDENTIALS"]))
user = auth.get_user_by_email(sys.argv[1])
auth.set_custom_user_claims(user.uid, {"role": "admin"})
print(f"{sys.argv[1]} is now a GPVC admin (sign out and in again to refresh the token).")
