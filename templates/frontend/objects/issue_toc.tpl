{**
 * templates/frontend/objects/issue_toc.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief View of an Issue which displays a full table of contents.
 *
 * @uses $issue Issue The issue
 * @uses $issueTitle string Title of the issue. May be empty
 * @uses $issueSeries string Vol/No/Year string for the issue
 * @uses $issueGalleys array Galleys for the entire issue
 * @uses $hasAccess bool Can this user access galleys for this context?
 * @uses $publishedArticles array Lists of articles published in this issue
 *   sorted by section.
 * @uses $primaryGenreIds array List of file genre ids for primary file types
 * @uses $sectionHeading string Tag to use (h2, h3, etc) for section headings
 *}

{* Indicate if this is only a preview *}
{if !$issue->getPublished()}
	{include file="frontend/components/notification.tpl" type="warning" messageKey="editor.issues.preview"}
{/if}

<div class="row">
	<header class="col-sm-8 issue">
		{if $requestedOp === "index"}
			<p class="metadata">{translate key="journal.currentIssue"}</p>
		{/if}
		{strip}
		{capture name="issueMetadata"}
			{if $issue->getShowVolume() || $issue->getShowNumber()}
				{if $issue->getShowVolume()}
					<span class="issue__volume">{translate key="issue.volume"} {$issue->getVolume()|escape}{if $issue->getShowNumber()}{translate key="common.commaListSeparator"}{/if}</span>
				{/if}
				{if $issue->getShowNumber()}
					<span class="issue__number">{translate key="issue.no"} {$issue->getNumber()|escape}. </span>
				{/if}
			{/if}
			{if $issue->getShowTitle()}
				<br/><span class="issue__title">{$issue->getLocalizedTitle()|escape}</span>
			{/if}
		{/capture}

		{* Use the issue's identification (e.g. only its year) when there's no volume, number or title to show *}
		{assign var=issueHeading value=$smarty.capture.issueMetadata|trim}
		{if $issueHeading === ""}
			{assign var=issueHeading value=$issue->getIssueIdentification()|escape}
		{/if}
		{if $requestedPage === "issue" && $issueHeading !== ""}
			<h1 class="issue__header">
				{$issueHeading}
			</h1>
		{elseif $issueHeading !== ""}
			<h2 class="issue__title">
				{$issueHeading}
			</h2>
		{/if}

		{* Pub IDs (eg - URN) *}
		{foreach from=$pubIdPlugins item=pubIdPlugin}
			{assign var=pubId value=$issue->getStoredPubId($pubIdPlugin->getPubIdType())}
			{if $pubId}
				{assign var="resolvingUrl" value=$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
				<p class="metadata">
					<strong>{$pubIdPlugin->getPubIdDisplayType()|escape}</strong>
					{if $resolvingUrl}
						<a href="{$resolvingUrl}">{$resolvingUrl}</a>
					{else}
						{$pubId|escape}
					{/if}
				</p>
			{/if}
		{/foreach}

		{* DOI *}
		{assign var=doiObject value=$issue->getData('doiObject')}
		{if $doiObject}
			{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
			<p class="metadata">
				<a href="{$doiUrl}">{$doiUrl}</a>
			</p>
		{/if}

		{if $includeIssuePublishDate && $issue->getDatePublished()}
			<p class="metadata">{translate key="submissions.published"} {$issue->getDatePublished()|date_format:$dateFormatLong}</p>
		{/if}
		{if $issue->getLocalizedDescription()}
			<div class="issue-desc">
				{assign var=stringLenght value=280}
				{assign var=issueDescription value=$issue->getLocalizedDescription()|strip_unsafe_html}
				{* Plain text for the shortened description: keep a space between blocks, but don't add one around inline tags *}
				{assign var=issueDescriptionText value=$issueDescription|regex_replace:'#</(p|div|li|h[1-6]|blockquote|td|th)>|<br\s*/?>#i':' '|strip_tags:false|unescape:"entity"|regex_replace:'/\s+/u':' '|trim}
				{if $issueDescriptionText|count_characters:true <= $stringLenght || $requestedPage == 'issue'}
					{$issueDescription}
				{else}
					{* Cut at $stringLenght characters, going back to a space only if there's one in the last 50 characters (e.g. not in Chinese or Japanese text) *}
					{assign var=issueDescriptionShort value=$issueDescriptionText|String_substr:0:($stringLenght+1)|regex_replace:'/\s+\S{0,50}$/u':''|String_substr:0:$stringLenght}
					<p>{$issueDescriptionShort|escape}…</p>
					<p>
						<a class="btn btn-secondary"
						   href="{url router=PKP\core\PKPApplication::ROUTE_PAGE op="view" page="issue" path=$issue->getBestIssueId()}">{translate key="issue.fullIssue"}</a>
					</p>
				{/if}
			</div>
		{/if}
		{/strip}

	</header>
</div>

{if $issueGalleys}
	<section class="issue-galleys">
		<hr/>
		<h2 class="issue-galleys__title">
			{translate key="issue.fullIssue"}
		</h2>
		{foreach from=$issueGalleys item=galley}
			{include file="frontend/objects/galley_link.tpl" parent=$issue labelledBy="issueTocGalleyLabel" purchaseFee=$currentJournal->getData('purchaseIssueFee') purchaseCurrency=$currentJournal->getData('currency')}
		{/foreach}
	</section>
{/if}

{assign var=contentTableInserted value=false}
{foreach name=sections from=$publishedSubmissions item=section key=sectionNumber}
	{if $section.articles}
		<hr/>
		<section class="issue-section">
			{if !$contentTableInserted}
				<h3 class="issue-section__toc-title">{translate key="issue.toc"}</h3>
				{assign var=contentTableInserted value=true}
			{/if}
			<header class="issue-section__header">
				<h3 class="issue-section__title">{$section.title|escape}</h3>
			</header>
			<ol class="issue-section__toc">
				{foreach from=$section.articles item=article}
					<li class="issue-section__toc-item">
						{include file="frontend/objects/article_summary.tpl"}
					</li>
				{/foreach}
			</ol>
		</section>
	{/if}
{/foreach}
