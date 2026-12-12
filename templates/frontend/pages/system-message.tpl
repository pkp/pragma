{**
 * templates/frontend/pages/system-message.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2000-2019 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * Generic message page.
 * Displays a simple message and (optionally) a return link.
 *}
{assign var="pageTitleTranslated" value=$title}
{include file="frontend/components/header.tpl"}

<main class="container main__content" id="main">
	<div class="row">
		<div class="offset-md-1 col-md-10 offset-lg-2 col-lg-8">
			<header class="main__header">
				<h1 class="main__title">
					<span>{$title}</span>
				</h1>
			</header>

			{$message|strip_unsafe_html}


			{if $backLink}
				<p class="cmp_back_link">
					<a class="btn btn-primary" href="{$backLink}">{$backLinkLabel}</a>
				</p>
			{/if}
		</div>
	</div>
</main>

{include file="frontend/components/footer.tpl"}
