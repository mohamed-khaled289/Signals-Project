# Signals Project

AES-GCM image encryption project for Signals and Systems.

We first implemented the project idea as **ChiperPix**, a Flutter software
application for encrypting and decrypting images with a password. Also, a
Python version of the same idea is included in this repository, so the
encryption process can be tried from a web page as well.

The project encrypts an image with a password using PBKDF2 to derive the
encryption key and AES-GCM for authenticated encryption. The encrypted
output looks like visual noise. Entering the correct password restores the
original image, while a wrong password or modified data is rejected.

## Contents

- **ChiperPix Flutter application** — the ChiperPix mobile application,
  built with Flutter. Its code is in the `ChiperPix Application` folder in this repository
  .
- **Python Code** — the web version of the image encryptor (Flask), in the
  `Python Code` folder.

## ChiperPix Application Screenshots

| Splash | Encrypt | Encryption Result |
| --- | --- | --- |
| ![Splash](ChiperPix%20Application/docs/screenshots/splash.png) | ![Encrypt](ChiperPix%20Application/docs/screenshots/encrypt.png) | ![Encryption Result](ChiperPix%20Application/docs/screenshots/encryption_result.png) |

| Decrypt | Decryption Result |
| --- | --- |
| ![Decrypt](ChiperPix%20Application/docs/screenshots/decrypt.png) | ![Decryption Result](ChiperPix%20Application/docs/screenshots/decryption_result.png) |

## How to Run

ChiperPix Flutter application:

```
flutter pub get
flutter run
```

Python web version (inside the `Python Code` folder):

```
pip install -r requirements.txt
python app.py
```

Then open http://127.0.0.1:5000 in your browser.
