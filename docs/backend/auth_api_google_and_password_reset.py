"""
CONTOH endpoint backend Django untuk dua fitur yang dipanggil aplikasi mobile:

    POST /api/v1/auth/google/           body: {"id_token": "..."}
    POST /api/v1/auth/password-reset/   body: {"email": "..."}

Letakkan di app auth backend (mis. `api/auth_extra.py`), lalu daftarkan di urls.py
(lihat bagian paling bawah). BELUM DIUJI terhadap backend ReBatik: sesuaikan nama
model/field (mis. `role`) dan gaya view (di sini Django biasa + JsonResponse).

Dependensi:      pip install google-auth
Settings:        GOOGLE_OAUTH_CLIENT_ID = os.environ["GOOGLE_OAUTH_CLIENT_ID"]
                 (isi dengan Web Client ID yang SAMA dengan GOOGLE_SERVER_CLIENT_ID di app)
                 EMAIL_BACKEND / EMAIL_HOST / EMAIL_HOST_USER / EMAIL_HOST_PASSWORD /
                 DEFAULT_FROM_EMAIL  (untuk dev: console.EmailBackend)
"""
import json
import re

from django.conf import settings
from django.contrib.auth import get_user_model, login
from django.contrib.auth.forms import PasswordResetForm
from django.http import JsonResponse
from django.middleware.csrf import get_token
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_POST
from google.auth.transport import requests as google_requests
from google.oauth2 import id_token as google_id_token

User = get_user_model()


def _body(request):
    try:
        return json.loads(request.body or b"{}")
    except ValueError:
        return {}


def _user_payload(user):
    # Samakan dengan respons /login/ yang sudah ada.
    return {
        "id": user.pk,
        "username": user.get_username(),
        "role": getattr(user, "role", None),
        "is_staff": user.is_staff,
    }


def _unique_username(email):
    base = re.sub(r"[^a-zA-Z0-9_.-]", "", email.split("@")[0]) or "user"
    name, i = base, 1
    while User.objects.filter(username=name).exists():
        i += 1
        name = f"{base}{i}"
    return name


@csrf_exempt
@require_POST
def google_login(request):
    token = _body(request).get("id_token")
    if not token:
        return JsonResponse({"detail": "id_token wajib diisi."}, status=400)
    try:
        info = google_id_token.verify_oauth2_token(
            token, google_requests.Request(), settings.GOOGLE_OAUTH_CLIENT_ID
        )
    except ValueError:
        return JsonResponse({"detail": "Token Google tidak valid."}, status=401)

    email = (info.get("email") or "").lower()
    if not email or not info.get("email_verified"):
        return JsonResponse({"detail": "Email Google belum terverifikasi."}, status=401)

    user = User.objects.filter(email__iexact=email).first()
    created = user is None
    if created:
        user = User(username=_unique_username(email), email=email)
        user.set_unusable_password()
        user.save()

    login(request, user, backend="django.contrib.auth.backends.ModelBackend")
    return JsonResponse(
        {"user": _user_payload(user), "csrfToken": get_token(request), "created": created}
    )


@csrf_exempt
@require_POST
def password_reset(request):
    email = (_body(request).get("email") or "").strip()
    form = PasswordResetForm({"email": email})
    if not form.is_valid():
        return JsonResponse({"detail": "Format email tidak valid."}, status=400)
    # Selalu balas 200 supaya tidak membocorkan email mana yang terdaftar.
    form.save(
        request=request,
        use_https=request.is_secure(),
        from_email=getattr(settings, "DEFAULT_FROM_EMAIL", None),
    )
    return JsonResponse({"detail": "Jika email terdaftar, link reset sudah dikirim."})


# ---- urls.py -------------------------------------------------------------
# from django.urls import include, path
# from .auth_extra import google_login, password_reset
#
# urlpatterns += [
#     path("api/v1/auth/google/", google_login),
#     path("api/v1/auth/password-reset/", password_reset),
#     # Halaman web tujuan link di email (wajib ada nama URL 'password_reset_confirm'):
#     path("accounts/", include("django.contrib.auth.urls")),
# ]
