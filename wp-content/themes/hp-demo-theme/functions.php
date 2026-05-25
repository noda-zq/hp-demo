<?php
/**
 * hp-demo-theme bootstrap.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

add_action( 'after_setup_theme', function () {
	add_theme_support( 'title-tag' );
	add_theme_support( 'post-thumbnails' );
	add_theme_support( 'responsive-embeds' );
	add_theme_support( 'html5', array( 'search-form', 'comment-form', 'comment-list', 'gallery', 'caption', 'style', 'script' ) );

	register_nav_menus( array(
		'primary' => __( 'Primary Navigation', 'hp-demo-theme' ),
		'footer'  => __( 'Footer Navigation', 'hp-demo-theme' ),
	) );
} );

add_action( 'wp_enqueue_scripts', function () {
	wp_enqueue_style(
		'hp-demo-theme-style',
		get_stylesheet_uri(),
		array(),
		wp_get_theme()->get( 'Version' )
	);

	wp_enqueue_style(
		'hp-demo-theme-fonts',
		'https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@300;400;500;600;700&family=Noto+Serif+JP:wght@300;400;500;600&display=swap',
		array(),
		null
	);
} );

/**
 * Block styles: give editors a small set of approved looks instead of free
 * styling so layouts stay coherent.
 */
add_action( 'init', function () {
	register_block_style( 'core/button', array(
		'name'  => 'ghost',
		'label' => __( 'Ghost (枠線)', 'hp-demo-theme' ),
	) );

	register_block_style( 'core/group', array(
		'name'  => 'card',
		'label' => __( 'Card (やわらかい影)', 'hp-demo-theme' ),
	) );

	register_block_style( 'core/group', array(
		'name'  => 'section-invert',
		'label' => __( 'Section / Invert (反転)', 'hp-demo-theme' ),
	) );

	register_block_style( 'core/heading', array(
		'name'  => 'eyebrow',
		'label' => __( 'Eyebrow (小見出し)', 'hp-demo-theme' ),
	) );
} );

add_action( 'wp_head', function () {
	?>
	<style>
		/* Sticky header so the site title stays in the top-left while scrolling */
		.wp-site-blocks > header.wp-block-template-part {
			position: sticky;
			top: 0;
			z-index: 100;
			background: var(--wp--preset--color--base);
			box-shadow: 0 2px 8px rgba(31, 27, 26, 0.04);
		}
		.wp-block-button.is-style-ghost .wp-block-button__link {
			background: transparent !important;
			color: var(--wp--preset--color--contrast) !important;
			border: 1px solid var(--wp--preset--color--contrast);
		}
		.wp-block-button.is-style-ghost .wp-block-button__link:hover {
			background: var(--wp--preset--color--contrast) !important;
			color: var(--wp--preset--color--base) !important;
		}
		.wp-block-group.is-style-card {
			background: var(--wp--preset--color--base);
			box-shadow: var(--wp--preset--shadow--soft);
			border-radius: 12px;
			padding: 2rem;
		}
		.wp-block-group.is-style-section-invert {
			background: var(--wp--preset--color--contrast);
			color: var(--wp--preset--color--base);
		}
		.wp-block-group.is-style-section-invert :is(h1,h2,h3,p,a,li) {
			color: var(--wp--preset--color--base);
		}
		.wp-block-heading.is-style-eyebrow {
			font-family: var(--wp--preset--font-family--sans) !important;
			font-size: 0.75rem !important;
			letter-spacing: 0.2em;
			text-transform: uppercase;
			color: var(--wp--preset--color--primary-dark);
			margin-bottom: 0.5rem;
		}
	</style>
	<?php
} );

/**
 * Block pattern category for this theme.
 */
add_action( 'init', function () {
	if ( function_exists( 'register_block_pattern_category' ) ) {
		register_block_pattern_category( 'hp-demo-theme', array(
			'label' => __( 'Lumiere Beauty Salon', 'hp-demo-theme' ),
		) );
	}
} );
