# hp-demo — WordPress リニューアル提案デモ

美容サロン「Lumiere Beauty Salon（架空）」を題材にした WordPress リニューアル提案用デモ。1 サイトに **顧客向け / 求人 / フランチャイズ加盟店向け** の 3 セクションを統合した構成です。

- 自作 FSE ブロックテーマ `hp-demo-theme`
- Docker Compose で WordPress + MySQL + phpMyAdmin + Mailpit + wp-cli を起動
- `scripts/seed.sh` で 10 ページ + ナビ + 初期投稿を一括投入

## 動作要件
- Docker Desktop（WSL2 バックエンド推奨）
- 8080 / 8081 / 8025 / 1025 番ポートが空いていること

## クイックスタート

```powershell
# 1) リポジトリのルートに移動
cd C:\Users\noda_yuki\hp-demo

# 2) .env を用意（初回のみ）
Copy-Item .env.example .env

# 3) コンテナ起動
docker compose up -d

# 4) WordPress 起動完了を待つ（30 秒程度）
# 5) シード投入（初回のみ）
docker compose exec wpcli bash /scripts/seed.sh

# 6) ブラウザでアクセス
#    サイト       : http://localhost:8080
#    管理画面     : http://localhost:8080/wp-admin/   (admin / .env の値)
#    phpMyAdmin   : http://localhost:8081
#    Mailpit (UI) : http://localhost:8025
```

## ディレクトリ
```
hp-demo/
├── docker-compose.yml
├── .env / .env.example
├── docs/setup.md            # 詳細セットアップ・トラブルシュート
├── scripts/
│   ├── seed.sh              # wp-cli でコンテンツ自動投入
│   └── seed-content.xml     # WXR 形式のシードデータ
└── wp-content/
    ├── themes/hp-demo-theme/   # 自作 FSE テーマ
    └── plugins/                # シードで自動インストール
```

## よく使うコマンド

```powershell
# 起動 / 停止
docker compose up -d
docker compose down

# 完全クリーン（DB も消す → 再シードでまっさらに）
docker compose down -v
docker compose up -d
docker compose exec wpcli bash /scripts/seed.sh

# wp-cli を叩く
docker compose exec wpcli wp plugin list
docker compose exec wpcli wp post list

# WordPress コンテナのログ
docker compose logs -f wordpress
```

## 詳細
詳しいセットアップ手順・トラブルシュートは [docs/setup.md](docs/setup.md) を参照。

## ライセンス
このリポジトリは提案デモ用途のみ。素材や文章は架空企業 "Lumiere Beauty Salon" 向けに作成したサンプル。
