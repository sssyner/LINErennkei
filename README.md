# 常連アプリ

店舗向けの常連客管理アプリ（Flutter + Cloud Functions）。
LINE Messaging APIと連携して、顧客とのチャット・一斉配信・投げ銭ランキングを管理する。

飲食店オーナーの知人が「常連さんとのLINEやりとりを一元管理したい」と言っていたので作った。

## 仕組み

```
顧客(LINE) → Webhook → Cloud Functions → Firestore → アプリ(Flutter)
アプリ → Cloud Functions → LINE Push API → 顧客(LINE)
投げ銭 → Stripe決済 → Webhook → Cloud Functions → Firestore
```

LINE側のWebhookをCloud Functionsで受けて、Firestoreにメッセージを保存。
アプリからの返信もCloud Functions経由でLINE Push APIを叩く。

## 技術構成

- Flutter + Riverpod + GoRouter
- Firebase Auth / Firestore / Cloud Functions (TypeScript)
- LINE Messaging API（Webhook受信 + Push送信）
- Stripe（投げ銭の決済処理、Webhook署名検証）
- qr_flutter（店頭掲示用QR生成）

## 主な画面

- チャット: 顧客ごとのメッセージ一覧、個別やりとり
- 常連リスト: 来店回数・ポイント・投げ銭額
- ランキング: 投げ銭のリーダーボード
- 設定: QR表示、LINE連携設定

## セットアップ

```bash
# Flutter
flutter pub get && flutterfire configure && flutter run

# Cloud Functions
cd functions && npm install
# LINE_CHANNEL_ACCESS_TOKEN, STRIPE_SECRET_KEY を環境変数に設定
firebase deploy --only functions
```

LINE Developers ConsoleでMessaging APIのWebhook URLにCloud FunctionsのURLを設定する必要あり。
