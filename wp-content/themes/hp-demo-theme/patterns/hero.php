<?php
/**
 * Title: Hero
 * Slug: hp-demo-theme/hero
 * Categories: hp-demo-theme
 * Description: トップページ用のヒーローセクション
 * Keywords: hero, top, salon
 */
?>
<!-- wp:cover {"customOverlayColor":"#1f1b1a","dimRatio":40,"minHeight":86,"minHeightUnit":"vh","contentPosition":"center center","isDark":true,"align":"full","style":{"spacing":{"padding":{"top":"6rem","bottom":"6rem","left":"var:preset|spacing|40","right":"var:preset|spacing|40"}}}} -->
<div class="wp-block-cover alignfull is-light" style="padding-top:6rem;padding-right:var(--wp--preset--spacing--40);padding-bottom:6rem;padding-left:var(--wp--preset--spacing--40);min-height:86vh">
	<span aria-hidden="true" class="wp-block-cover__background has-background-dim-40 has-background-dim" style="background-color:#1f1b1a"></span>
	<img class="wp-block-cover__image-background" alt="" src="https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=2000&q=70" data-object-fit="cover"/>
	<div class="wp-block-cover__inner-container">
		<!-- wp:group {"layout":{"type":"constrained","contentSize":"900px"}} -->
		<div class="wp-block-group">
			<!-- wp:heading {"textAlign":"center","className":"is-style-eyebrow","level":2,"textColor":"accent"} -->
			<h2 class="wp-block-heading has-text-align-center is-style-eyebrow has-accent-color has-text-color">Lumiere Beauty Salon</h2>
			<!-- /wp:heading -->

			<!-- wp:heading {"textAlign":"center","level":1,"style":{"typography":{"fontFamily":"'Noto Serif JP', serif","fontSize":"3rem","lineHeight":"1.4"},"color":{"text":"#ffffff"}}} -->
			<h1 class="wp-block-heading has-text-align-center has-text-color" style="color:#ffffff;font-family:'Noto Serif JP', serif;font-size:3rem;line-height:1.4">あなたの美しさに、<br>寄り添うサロン。</h1>
			<!-- /wp:heading -->

			<!-- wp:paragraph {"align":"center","style":{"color":{"text":"#f5efe9"},"spacing":{"margin":{"top":"1.5rem"}}}} -->
			<p class="has-text-align-center has-text-color" style="color:#f5efe9;margin-top:1.5rem">日々の暮らしの中で、自分を整える静かな時間を。<br>髪と心が、ふっとほどけるような時間をお届けします。</p>
			<!-- /wp:paragraph -->

			<!-- wp:buttons {"layout":{"type":"flex","justifyContent":"center"},"style":{"spacing":{"margin":{"top":"2.5rem"}}}} -->
			<div class="wp-block-buttons" style="margin-top:2.5rem">
				<!-- wp:button -->
				<div class="wp-block-button"><a class="wp-block-button__link wp-element-button" href="/contact/">ご予約・お問い合わせ</a></div>
				<!-- /wp:button -->

				<!-- wp:button {"className":"is-style-ghost","textColor":"base"} -->
				<div class="wp-block-button is-style-ghost has-base-color has-text-color"><a class="wp-block-button__link wp-element-button" href="/menu/">メニューを見る</a></div>
				<!-- /wp:button -->
			</div>
			<!-- /wp:buttons -->
		</div>
		<!-- /wp:group -->
	</div>
</div>
<!-- /wp:cover -->
