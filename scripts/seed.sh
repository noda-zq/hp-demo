#!/usr/bin/env bash
set -euo pipefail

# ===========================================================
# hp-demo : WordPress seed script (idempotent)
# Run via:  docker compose exec wpcli bash /scripts/seed.sh
# ===========================================================

WP="wp --allow-root --path=/var/www/html"

echo "==> Waiting for database..."
until $WP db query "SELECT 1" --skip-column-names >/dev/null 2>&1; do
  sleep 2
done

# --- 1) Core install (skip if already installed) ---
if ! $WP core is-installed >/dev/null 2>&1; then
  echo "==> Installing WordPress core..."
  $WP core install \
    --url="${WP_SITE_URL:-http://localhost:8080}" \
    --title="${WP_SITE_TITLE:-Lumiere Beauty Salon}" \
    --admin_user="${WP_ADMIN_USER:-admin}" \
    --admin_password="${WP_ADMIN_PASSWORD:-admin}" \
    --admin_email="${WP_ADMIN_EMAIL:-admin@example.com}" \
    --skip-email
else
  echo "==> WordPress already installed, skipping core install."
fi

# --- 2) Locale and basic options ---
echo "==> Configuring options..."
$WP language core install ja --activate || true
$WP option update timezone_string "Asia/Tokyo"
$WP option update date_format "Y年n月j日"
$WP option update time_format "G:i"
$WP option update blogdescription "あなたの美しさに、寄り添うサロン。"
$WP option update permalink_structure "/%postname%/"
$WP rewrite flush

# --- 3) Activate custom theme ---
echo "==> Activating hp-demo-theme..."
$WP theme activate hp-demo-theme

# --- 4) Install + activate plugins ---
echo "==> Installing plugins..."
PLUGINS=(
  contact-form-7
  instagram-feed
  seo-simple-pack
  all-in-one-wp-migration
)
for p in "${PLUGINS[@]}"; do
  if ! $WP plugin is-installed "$p" >/dev/null 2>&1; then
    $WP plugin install "$p" --activate
  else
    $WP plugin activate "$p" || true
  fi
done

# --- 5) Create pages (idempotent: skip if slug exists) ---
echo "==> Creating pages..."

create_page() {
  local slug="$1"
  local title="$2"
  local content="$3"
  if $WP post list --post_type=page --name="$slug" --field=ID | grep -q .; then
    echo "    - page exists: $slug"
  else
    $WP post create \
      --post_type=page \
      --post_status=publish \
      --post_title="$title" \
      --post_name="$slug" \
      --post_content="$content" \
      > /dev/null
    echo "    + created: $slug"
  fi
}

create_page "home" "ホーム" '<!-- wp:pattern {"slug":"hp-demo-theme/hero"} /-->
<!-- wp:pattern {"slug":"hp-demo-theme/services"} /-->
<!-- wp:pattern {"slug":"hp-demo-theme/recruit-cta"} /-->
<!-- wp:pattern {"slug":"hp-demo-theme/franchise-cta"} /-->'

create_page "about" "当サロンについて" '<!-- wp:heading {"level":1} --><h1>当サロンについて</h1><!-- /wp:heading -->
<!-- wp:paragraph --><p>Lumiere Beauty Salon は、日々の暮らしの中で「自分を整える時間」をいちばん大切にしているお客様のためのサロンです。一人ひとりの髪質・骨格・ライフスタイルに合わせた施術と、肩肘張らない居心地のよい空間づくりを心がけています。</p><!-- /wp:paragraph -->
<!-- wp:heading {"level":2} --><h2>大切にしていること</h2><!-- /wp:heading -->
<!-- wp:list --><ul><li>カウンセリングに時間をかけ、押し付けない提案を</li><li>肌や髪にやさしい薬剤・素材を選定</li><li>ご来店から退店まで、静かで落ち着いた時間を</li></ul><!-- /wp:list -->'

create_page "menu" "メニュー・料金" '<!-- wp:heading {"level":1} --><h1>メニュー・料金</h1><!-- /wp:heading -->
<!-- wp:paragraph --><p>初めての方は「ご新規様カウンセリング（無料）」付きのコースを推奨しています。料金は税込価格です。</p><!-- /wp:paragraph -->
<!-- wp:heading {"level":3} --><h3>カット</h3><!-- /wp:heading -->
<!-- wp:list --><ul><li>レディースカット ¥5,500</li><li>メンズカット ¥4,400</li><li>キッズカット（小学生以下）¥2,200</li></ul><!-- /wp:list -->
<!-- wp:heading {"level":3} --><h3>カラー</h3><!-- /wp:heading -->
<!-- wp:list --><ul><li>シングルカラー ¥7,700〜</li><li>ハイライト ¥11,000〜</li><li>白髪染め ¥6,600〜</li></ul><!-- /wp:list -->
<!-- wp:heading {"level":3} --><h3>トリートメント・ヘッドスパ</h3><!-- /wp:heading -->
<!-- wp:list --><ul><li>システムトリートメント ¥3,300</li><li>炭酸ヘッドスパ 30分 ¥4,400</li></ul><!-- /wp:list -->'

create_page "staff" "スタッフ紹介" '<!-- wp:heading {"level":1} --><h1>スタッフ紹介</h1><!-- /wp:heading -->
<!-- wp:heading {"level":3} --><h3>店長 / 高橋 美咲</h3><!-- /wp:heading -->
<!-- wp:paragraph --><p>サロン歴 12 年。ナチュラルで似合わせのカラーリングを得意とします。骨格と毛流れの読み取りに自信あり。</p><!-- /wp:paragraph -->
<!-- wp:heading {"level":3} --><h3>スタイリスト / 佐藤 蓮</h3><!-- /wp:heading -->
<!-- wp:paragraph --><p>サロン歴 8 年。メンズショート / 刈り上げのデザインカットが得意。落ち着いた接客スタイル。</p><!-- /wp:paragraph -->
<!-- wp:heading {"level":3} --><h3>アシスタント / 中村 結衣</h3><!-- /wp:heading -->
<!-- wp:paragraph --><p>研修中。シャンプー・ヘッドスパ担当。お客様一人ひとりに丁寧に向き合います。</p><!-- /wp:paragraph -->'

create_page "contact" "ご予約・お問い合わせ" '<!-- wp:heading {"level":1} --><h1>ご予約・お問い合わせ</h1><!-- /wp:heading -->
<!-- wp:paragraph --><p>下記フォームよりお気軽にお問い合わせください。通常、3 営業日以内にスタッフよりご返信いたします。</p><!-- /wp:paragraph -->
<!-- wp:shortcode -->[contact-form-7 id="1" title="お問い合わせ"]<!-- /wp:shortcode -->
<!-- wp:heading {"level":2} --><h2>店舗情報</h2><!-- /wp:heading -->
<!-- wp:list --><ul><li>住所：東京都渋谷区サンプル 1-2-3 サンプルビル 2F</li><li>営業時間：10:00 〜 20:00（最終受付 18:30）</li><li>定休日：火曜日</li><li>電話：03-0000-0000</li></ul><!-- /wp:list -->'

create_page "blog" "ブログ" '<!-- wp:paragraph --><p>サロンからのお知らせ・スタイル提案・ヘアケアの豆知識をお届けします。</p><!-- /wp:paragraph -->
<!-- wp:latest-posts {"postsToShow":6,"displayPostDate":true,"displayFeaturedImage":true,"featuredImageAlign":"center"} /-->'

create_page "recruit" "求人情報" '<!-- wp:heading {"level":1} --><h1>採用情報 / Recruit</h1><!-- /wp:heading -->
<!-- wp:paragraph --><p>Lumiere Beauty Salon では、お客様の人生に寄り添う仲間を募集しています。技術はもちろん、人と向き合う時間を大切にできる方を歓迎します。</p><!-- /wp:paragraph -->
<!-- wp:heading {"level":2} --><h2>募集職種</h2><!-- /wp:heading -->
<!-- wp:list --><ul><li>スタイリスト（経験者 / 月給 28 万円〜）</li><li>アシスタント（未経験可 / 月給 21 万円〜）</li><li>受付スタッフ（パート / 時給 1,200 円〜）</li></ul><!-- /wp:list -->
<!-- wp:heading {"level":2} --><h2>働く環境</h2><!-- /wp:heading -->
<!-- wp:list --><ul><li>完全週休 2 日制（火曜＋シフト 1 日）</li><li>研修制度（外部講師招聘あり）</li><li>産休 / 育休取得実績あり</li><li>社割 50% OFF</li></ul><!-- /wp:list -->
<!-- wp:paragraph --><p>ご応募・ご質問は <a href="/contact/">お問い合わせフォーム</a> よりお気軽にどうぞ。</p><!-- /wp:paragraph -->'

create_page "franchise" "フランチャイズ加盟店募集" '<!-- wp:heading {"level":1} --><h1>フランチャイズ加盟店募集 / Franchise</h1><!-- /wp:heading -->
<!-- wp:paragraph --><p>Lumiere Beauty Salon のブランド・ノウハウを活かして、あなたの街に新たなサロンを開きませんか。少人数から始められる「スモール出店モデル」と、複店舗展開向けの「フラッグシップモデル」をご用意しています。</p><!-- /wp:paragraph -->
<!-- wp:heading {"level":2} --><h2>加盟のメリット</h2><!-- /wp:heading -->
<!-- wp:list --><ul><li>本部による開業支援（物件選定 / 内装 / 採用）</li><li>独自の薬剤仕入れルートで原価率を低減</li><li>共通の予約システム・顧客管理を提供</li><li>月次の運営会議で全店ベストプラクティスを共有</li></ul><!-- /wp:list -->
<!-- wp:heading {"level":2} --><h2>加盟までの流れ</h2><!-- /wp:heading -->
<!-- wp:list {"ordered":true} --><ol><li>お問い合わせ・初回面談</li><li>事業計画ご提示・本部審査</li><li>加盟契約・物件選定</li><li>研修（4 週間）・開業</li></ol><!-- /wp:list -->
<!-- wp:paragraph --><p>資料請求は <a href="/contact/">お問い合わせフォーム</a> から。「フランチャイズ希望」とご記入ください。</p><!-- /wp:paragraph -->'

create_page "privacy" "プライバシーポリシー" '<!-- wp:heading {"level":1} --><h1>プライバシーポリシー</h1><!-- /wp:heading -->
<!-- wp:paragraph --><p>Lumiere Beauty Salon（以下「当サロン」）は、お客様の個人情報を適切に保護することが社会的責務であると認識し、関係法令を遵守するとともに、以下の方針に基づき個人情報の管理に取り組みます。</p><!-- /wp:paragraph -->
<!-- wp:heading {"level":2} --><h2>個人情報の取得・利用目的</h2><!-- /wp:heading -->
<!-- wp:paragraph --><p>お問い合わせ対応、ご予約管理、ご案内送付など、お客様にサービスを提供する目的でのみ利用いたします。</p><!-- /wp:paragraph -->'

create_page "sitemap" "サイトマップ" '<!-- wp:heading {"level":1} --><h1>サイトマップ</h1><!-- /wp:heading -->
<!-- wp:page-list /-->'

# --- 6) Front page settings ---
echo "==> Setting front page and posts page..."
HOME_ID=$($WP post list --post_type=page --name=home --field=ID | head -n1)
BLOG_ID=$($WP post list --post_type=page --name=blog --field=ID | head -n1)
if [ -n "$HOME_ID" ]; then
  $WP option update show_on_front "page"
  $WP option update page_on_front "$HOME_ID"
fi
if [ -n "$BLOG_ID" ]; then
  $WP option update page_for_posts "$BLOG_ID"
fi

# --- 7) Sample blog posts ---
echo "==> Creating sample blog posts..."
create_post() {
  local title="$1"
  local content="$2"
  if $WP post list --post_type=post --s="$title" --field=ID | grep -q .; then
    echo "    - post exists: $title"
  else
    $WP post create \
      --post_type=post \
      --post_status=publish \
      --post_title="$title" \
      --post_content="$content" > /dev/null
    echo "    + created post: $title"
  fi
}
create_post "梅雨時期のうねり対策｜サロン目線のホームケア3選" "<p>湿気が増える季節、朝のスタイリングが決まらないというお声を多くいただきます。今回はサロンが本当におすすめできるホームケアを3つご紹介します。</p>"
create_post "2026 春夏のカラートレンド｜柔らかさのあるベージュ系" "<p>明るすぎず暗すぎず、肌をきれいに見せるベージュ系のカラーが今シーズン人気です。スタイル写真とともにご紹介します。</p>"
create_post "新人スタッフ紹介｜中村結衣がデビューしました" "<p>4月から研修を続けていた中村が、シャンプー＆ヘッドスパ担当としてデビューしました。指名予約もお受けしています。</p>"

# --- 8) Nav menu ---
echo "==> Building primary menu..."
if ! $WP menu list --fields=slug --format=csv | grep -q '^primary$'; then
  $WP menu create "Primary"
fi
# Clear existing items, then re-add (idempotent)
for ITEM_ID in $($WP menu item list primary --fields=db_id --format=ids 2>/dev/null); do
  $WP menu item delete "$ITEM_ID" >/dev/null 2>&1 || true
done
add_menu_item() {
  local slug="$1"
  local label="$2"
  local pid
  pid=$($WP post list --post_type=page --name="$slug" --field=ID | head -n1)
  if [ -n "$pid" ]; then
    $WP menu item add-post primary "$pid" --title="$label" >/dev/null
  fi
}
add_menu_item "home" "ホーム"
add_menu_item "about" "サロン紹介"
add_menu_item "menu" "メニュー・料金"
add_menu_item "staff" "スタッフ"
add_menu_item "blog" "ブログ"

# Assign menu to location (theme must register 'primary' in functions.php)
$WP menu location assign primary primary || true

# --- 9) Contact Form 7 default form ---
echo "==> Configuring Contact Form 7..."
# CF7 ships with one form id=1 by default after activation; just verify
if $WP cf7 list >/dev/null 2>&1; then
  echo "    cf7 available"
fi

echo "==> Done. Open http://localhost:8080"
