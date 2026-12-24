# AES-GCM Image Encryptor

A small web app that encrypts an image with a password and decrypts it back.
Encryption uses AES-256-GCM with a key derived from the password by
PBKDF2-HMAC-SHA256 (600,000 iterations), a random salt and a random IV.
The encrypted result is downloaded as an `.imgenc` package file.

## Run it

Install the requirements once:

```
pip install -r requirements.txt
```

Then start the app:

```
python app.py
```

Open http://127.0.0.1:5000 in your browser.

To open it from a phone on the same network:

```
python app.py --lan
```

## How to use

1. Press **Pick Image** and choose an image.
2. Type a **Password** and press **Encrypt**.
3. Press **Download** to save the encrypted `.imgenc` package.
4. To decrypt later, press **Pick Image**, choose the `.imgenc` package,
   type the same password, and press **Decrypt**.
5. **Start Again** clears everything.
