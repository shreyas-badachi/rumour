# Rumour — Anonymous Room Code Chat App

## Tech Stack

Flutter
Firebase Cloud Firestore
SharedPreferences
HTTP API

---

## Features

* Join or create chat room using room code
* Random anonymous identity per room
* Realtime messaging
* Pagination for chat history
* Offline persistence
* Date separators
* Dark and light mode

---

## Architecture

The app follows MVVM architecture.

### Structure

lib/

core/
services/
utils/

features/

room/
view/
model/

chat/
view/
model/

---

## Firestore Data Structure

rooms (collection)

roomId (document)

messages (subcollection)

messageId

text
senderId
senderName
timestamp

---

## How to Run

flutter pub get

flutter run

---

## APK

Download APK:

[Add Google Drive link]

---

## Demo Video

Watch demo:

[Add video link]
