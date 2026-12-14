{**
 * templates/frontend/objects/latest_article.tpl
 *
 * Copyright (c) 2014-2026 Simon Fraser University
 * Copyright (c) 2003-2026 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief The journal's most recently published articles, for the homepage
 *
 * @uses $articles LengthAwarePaginator Published articles, newest first
 * @uses $heading string HTML heading element, default: h2
 *}
<section class="issue-section latest-articles">
	<{$heading|default:"h2"} class="issue-section__toc-title">
		{translate key="submissions.published.latest"}
	</{$heading|default:"h2"}>
	<ol class="issue-section__toc">
		{foreach from=$articles item=article}
			<li class="issue-section__toc-item">
				{include file="frontend/objects/article_summary.tpl"}
			</li>
		{/foreach}
	</ol>
	<div>
		{page_info iterator=$articles}
		{page_links iterator=$articles name="publishedPublications"}
	</div>
</section>
