"""AES-GCM Image Encryptor.  Run: python app.py  (add --lan to open it from a phone)"""
import base64, io, os, struct, sys

from cryptography.exceptions import InvalidTag
from cryptography.hazmat.primitives import hashes
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.kdf.pbkdf2 import PBKDF2HMAC
from flask import Flask, jsonify, render_template, request
from PIL import Image, ImageOps

app = Flask(__name__)
app.config["MAX_CONTENT_LENGTH"] = 16 * 1024 * 1024

MAGIC, MAX_SIDE, ITERATIONS = b"IMGE1", 1024, 600_000
HEADER = len(MAGIC) + 8          # magic + width + height
PREFIX = HEADER + 16 + 12        # + salt + iv


def derive_key(password, salt):
    kdf = PBKDF2HMAC(algorithm=hashes.SHA256(), length=32, salt=salt, iterations=ITERATIONS)
    return kdf.derive(password.encode("utf-8"))


def encrypt_image(img, password):
    header = MAGIC + struct.pack(">II", *img.size)
    salt, iv = os.urandom(16), os.urandom(12)
    # the header is authenticated too, so changing width/height is detected
    ct = AESGCM(derive_key(password, salt)).encrypt(iv, img.tobytes(), header)
    return header + salt + iv + ct


def decrypt_package(package, password):
    if len(package) < PREFIX + 16 or not package.startswith(MAGIC):
        raise ValueError("This file is not an encrypted package from this app.")
    header = package[:HEADER]
    salt, iv = package[HEADER:HEADER + 16], package[HEADER + 16:PREFIX]
    pixels = AESGCM(derive_key(password, salt)).decrypt(iv, package[PREFIX:], header)
    size = struct.unpack(">II", header[len(MAGIC):])
    return Image.frombytes("RGB", size, pixels)


def png_url(img):
    buf = io.BytesIO()
    img.save(buf, "PNG")
    return "data:image/png;base64," + base64.b64encode(buf.getvalue()).decode()


def fail(message):
    return jsonify(error=message), 400


@app.get("/")
def index():
    return render_template("index.html")


@app.post("/encrypt")
def encrypt():
    file, password = request.files.get("image"), request.form.get("password", "")
    if not file:
        return fail("Pick an image first.")
    if not password:
        return fail("Enter a password first.")
    try:
        img = ImageOps.exif_transpose(Image.open(file.stream)).convert("RGB")
    except Exception:
        return fail("This file is not a supported image.")
    img.thumbnail((MAX_SIDE, MAX_SIDE))
    package = encrypt_image(img, password)
    cipher = package[PREFIX:-16]
    return jsonify(
        package=base64.b64encode(package).decode(),
        original=png_url(img),
        noise=png_url(Image.frombytes("RGB", img.size, cipher)),
    )


@app.post("/decrypt")
def decrypt():
    file, password = request.files.get("package"), request.form.get("password", "")
    if not file:
        return fail("No encrypted package. Encrypt an image or pick a package first.")
    if not password:
        return fail("Enter a password first.")
    try:
        img = decrypt_package(file.read(), password)
    except InvalidTag:
        return fail("Wrong password, or the data was modified.")
    except ValueError as e:
        return fail(str(e))
    return jsonify(image=png_url(img))


@app.errorhandler(413)
def too_large(_):
    return jsonify(error="The file is larger than 16 MB."), 413


if __name__ == "__main__":
    lan = "--lan" in sys.argv
    # HTTPS on the network so the password is not sent as plain text
    app.run(host="0.0.0.0" if lan else "127.0.0.1", port=5000,
            ssl_context="adhoc" if lan else None)
