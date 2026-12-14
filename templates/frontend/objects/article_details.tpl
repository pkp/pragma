{**
 * templates/frontend/objects/article_details.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief View of an Article which displays all details about the article.
 *  Expected to be primary object on the page.
 *
 * Core components are produced manually below. Additional components can added
 * via plugins using the hooks provided:
 *
 * Templates::Article::Main
 * Templates::Article::Details
 *
 * @uses $article Submission This article
 * @uses $publication Publication The publication being displayed
 * @uses $firstPublication Publication The first published version of this article
 * @uses $currentPublication Publication The most recently published version of this article
 * @uses $issue Issue The issue this article is assigned to
 * @uses $section Section The journal section this article is assigned to
 * @uses $primaryGalleys array List of article galleys that are not supplementary or dependent
 * @uses $supplementaryGalleys array List of article galleys that are supplementary
 * @uses $keywords array List of keywords assigned to this article
 * @uses $pubIdPlugins Array of pubId plugins which this article may be assigned
 * @uses $licenseTerms string License terms
 * @uses $licenseUrl string URL to license. Only assigned if license should be
 *   included with published articles.
 * @uses $ccLicenseBadge string An image and text with details about the license
 *
 * @hook Templates::Article::Main []
 * @hook Templates::Article::Details []
 * @hook Templates::Article::Details::Reference []
 *}

<article>
	<header class="row main__header">
		{* Indicate if this is only a preview *}
		{if $publication->getData('status') !== PKP\submission\PKPSubmission::STATUS_PUBLISHED}
			<div role="alert">
				{capture assign="submissionUrl"}{url page="dashboard" op="editorial" workflowSubmissionId=$article->getId()}{/capture}
				{translate key="submission.viewingPreview" url=$submissionUrl}
			</div>
		{* Notification that this is an old version *}
		{elseif $currentPublication->getId() !== $publication->getId()}
		<div role="alert">
			{capture assign="latestVersionUrl"}{url page="article" op="view" path=$article->getBestId()}{/capture}
			{translate key="submission.outdatedVersion"
				datePublished=$publication->getData('datePublished')|date_format:$dateFormatShort
				urlRecentVersion=$latestVersionUrl|escape
			}
		</div>
		{/if}

		<div class="col-md-9">
			{* Issue title & section *}
			{if $issue}
				<p class="metadata">
					<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">
						{$issue->getIssueSeries()|escape}
						{if $issue->getShowTitle()}
							<br>
							<strong>{$issue->getLocalizedTitle()|escape}</strong>
						{/if}
					</a>
				</p>
			{/if}
			{if $section}
				<p class="metadata">{$section->getLocalizedTitle()|escape}</p>
			{/if}

			{* Article title *}
			<h1 class="main__title">
				{$publication->getLocalizedFullTitle(null, 'html')|strip_unsafe_html}
			</h1>

			{* DOI *}
			{if $doiObject}
				{assign var="doiUrl" value=$doiObject->getData('resolvingUrl')|escape}
				<p class="metadata">
					<a href="{$doiUrl}">{$doiUrl}</a>
				</p>
			{/if}

			{* PubIds (other than DOI; requires plugins) *}
			{foreach from=$pubIdPlugins item=pubIdPlugin}
				{if $pubIdPlugin->getPubIdType() == 'doi'}
					{continue}
				{/if}
				{assign var=pubId value=$publication->getStoredPubId($pubIdPlugin->getPubIdType())}
				{if $pubId}
					<p class="metadata">
						<strong>{$pubIdPlugin->getPubIdDisplayType()|escape}</strong>
						{assign var="pubIdUrl" value=$pubIdPlugin->getResolvingURL($currentJournal->getId(), $pubId)|escape}
						{if $pubIdUrl}
							<a id="pub-id::{$pubIdPlugin->getPubIdType()|escape}" href="{$pubIdUrl}">
								{$pubIdUrl}
							</a>
						{else}
							{$pubId|escape}
						{/if}
					</p>
				{/if}
			{/foreach}

			{* Date published *}
			{if $publication->getData('datePublished')}
				<p class="metadata">
					{translate key="submissions.published"}
					{* If this is the original version *}
					{if $firstPublication->getID() === $publication->getId()}
						{$firstPublication->getData('datePublished')|date_format:$dateFormatShort}
					{* If this is an updated version *}
					{else}
						{translate key="submission.updatedOn" datePublished=$firstPublication->getData('datePublished')|date_format:$dateFormatShort dateUpdated=$publication->getData('datePublished')|date_format:$dateFormatShort}
					{/if}
				</p>
			{/if}

			{* Authors & affiliations *}
			{assign var="authors" value=$publication->getData('authors')}
			{assign var="hasAffiliations" value=false}

			{foreach from=$authors item=author}
				{if count($author->getAffiliations()) > 0}
					{assign var="hasAffiliations" value=true}
					{break}
				{/if}
			{/foreach}

			{if $authors}
				<ul class="metadata">
					{foreach from=$authors name=authors item=authorString key=authorStringKey}
						{strip}
							<li>
								{$authorString->getFullName()|escape}
								{if $authorString->getData('orcid')}
                                    <a href="{$authorString->getData('orcid')|escape}" aria-label="{translate key="common.editorialHistory.page.orcidLink" name=$authorString->getFullName()|escape}">
                                        {if $authorString->hasVerifiedOrcid()}
                                            {$orcidIcon}
                                        {else}
                                            {$orcidUnauthenticatedIcon}
                                        {/if}
                                    </a>
								{/if}
							</li>
						{/strip}{if !$smarty.foreach.authors.last}{translate key="common.commaListSeparator"}{/if}
					{/foreach}
				</ul>
			{/if}

			{if $hasAffiliations}
				<p>
					<button class="btn btn-secondary" type="button" data-bs-toggle="collapse" data-bs-target="#authorAffiliations" aria-expanded="false" aria-controls="authorAffiliations">
						{if $hasAffiliations > 1}
							{translate key="user.affiliations"}
						{else}
							{translate key="user.affiliation"}
						{/if}
				    </button>
				</p>
				<div class="collapse metadata" id="authorAffiliations">
					{foreach from=$authors item=author}
					 <div>
						 <strong>{$author->getFullName()|escape}</strong><br>
						 {if $author->getLocalizedContributorRoleNames()}
							 {foreach $author->getLocalizedContributorRoleNames() as $contributorRoleName}
								 {strip}
								 {$contributorRoleName|escape}
								 {if !$contributorRoleName@last}{translate key="common.commaListSeparator"}{/if}
								 {/strip}
							 {/foreach}
							 <br>
						 {/if}
						 {if $author->getData('creditRoles')->isNotEmpty()}
							 {foreach $author->getData('creditRoles') as $credit}
								 {strip}
								 {$creditRoleTerms.roles[$credit.role]|escape}
								 {if $creditRoleTerms.degrees[$credit.degree]}
									 &nbsp;({$creditRoleTerms.degrees[$credit.degree]|escape})
								 {/if}
								 {if !$credit@last}{translate key="common.commaListSeparator"}{/if}
								 {/strip}
							 {/foreach}
							 <br>
						 {/if}
						 {assign var="renderedAffiliation" value=false}
						 {foreach name="affiliations" from=$author->getAffiliations() item="affiliation"}
							 {if $affiliation->getLocalizedName() || $affiliation->getRor()}
								 {if $renderedAffiliation}{translate key="common.commaListSeparator"}{/if}
								 {if $affiliation->getLocalizedName()}{$affiliation->getLocalizedName()|escape}{/if}
								 {if $affiliation->getRor()}
									 <a class="article__rorImage" href="{$affiliation->getRor()|escape}">{$rorIdIcon|trim}</a>
								 {/if}
								 {assign var="renderedAffiliation" value=true}
							 {/if}
						 {/foreach}
						<br><br>
                     </div>
					{/foreach}
				</div>
			{/if}

		</div>

		<section class="col-md-3">
			{* Article or issue cover image *}
			{if $publication->getLocalizedData('coverImage') || ($issue && $issue->getLocalizedCoverImage())}
				{if $publication->getLocalizedData('coverImage')}
					{assign var="coverImage" value=$publication->getLocalizedData('coverImage')}
					<img
						class="img-fluid"
						src="{$publication->getLocalizedCoverImageUrl($article->getData('contextId'))|escape}"
						alt="{$coverImage.altText|escape|default:''}"
					>
				{elseif $issue}
					<a href="{url page="issue" op="view" path=$issue->getBestIssueId()}">
						<img
							class="img-fluid"
							src="{$issue->getLocalizedCoverImageUrl()|escape}"
							alt="{$issue->getLocalizedCoverImageAltText()|default:$issue->getIssueIdentification()|escape}"
						>
					</a>
				{/if}
			{/if}
		</section>
	</header>

	<div class="row" id="mainArticleContent">
		<aside class="col-lg-3 order-lg-2">
      	{* Display other versions *}
			{if $publication->getData('datePublished')}
				{if count($article->getPublishedPublications()) > 1}
					<section>
						<h2>{translate key="submission.versions"}</h2>
						<ul>
							{foreach from=array_reverse($article->getPublishedPublications()) item=iPublication}
								{capture assign="name"}{translate key="submission.versionIdentity" datePublished=$iPublication->getData('datePublished')|date_format:$dateFormatShort version=$iPublication->getData('versionString')}{/capture}
								<li>
									{if $iPublication->getId() === $publication->getId()}
										{$name}
									{elseif $iPublication->getId() === $currentPublication->getId()}
										<a href="{url page="article" op="view" path=$article->getBestId()}">{$name}</a>
									{else}
										<a href="{url page="article" op="view" path=$article->getBestId()|to_array:"version":$iPublication->getId()}">{$name}</a>
									{/if}
								</li>
							{/foreach}
						</ul>
					</section>
				{/if}
			{/if}

			{* Categories article is in *}
			{if $categories}
				<section>
					<h2>{translate key="category.category"}</h2>
					<ul>
						{foreach from=$categories item=category}
							<li>
								<a href="{url router=PKP\core\PKPApplication::ROUTE_PAGE page="catalog" op="category" path=$category->getPath()|escape}">{$category->getLocalizedTitle()|escape}</a>
							</li>
						{/foreach}
					</ul>
				</section>
			{/if}

			{* Article number *}
			{if $publication->getData('articleNumber')}
				<section>
					<h2>{translate key="submission.articleNumber"}</h2>
					<p>{$publication->getData('articleNumber')|escape}</p>
				</section>
			{/if}

			{* Data Availability Statement *}
			{assign 'dataAvailability' $publication->getLocalizedData('dataAvailability')}
			{if $dataAvailability}
				<section id="data-availability-statement">
					<h2>{translate key="submission.dataAvailability"}</h2>
					{$dataAvailability|strip_unsafe_html}
				</section>
			{/if}

			{* Funding Statement *}
			{if $publication->getLocalizedData('fundingStatement')}
				<section id="funding-statement">
					<h2>{translate key="submission.fundingStatement"}</h2>
					{$publication->getLocalizedData('fundingStatement')|strip_unsafe_html}
				</section>
			{/if}

			{* Funders *}
			{if $article->getData('funders')->isNotEmpty()}
				<section class="article-funders" id="funding-data">
					<h2>{translate key="submission.funders"}</h2>
					<ul>
						{foreach from=$article->getData('funders') item=funder}
							<li>
								<span class="funder">
									{$funder->getLocalizedData('name')|escape}
									{if $funder->ror}<a class="article__rorImage" href="{$funder->ror|escape}">{$rorIdIcon|trim}</a>{/if}
								</span>
								{if $funder->grants}
									<ul>
										{foreach from=$funder->grants item=grant}
											<li>
												{if $grant.grantName}<span>{$grant.grantName|escape}</span><br />{/if}
												{if $grant.grantNumber}<span>{translate key="submission.funders.funder.grant.number"} {$grant.grantNumber|escape}</span><br />{/if}
												{if $grant.grantDoi}<span>{translate key="submission.funders.funder.grant.doi"} <a href="https://doi.org/{$grant.grantDoi|escape}">https://doi.org/{$grant.grantDoi|escape}</a></span>{/if}
											</li>
										{/foreach}
									</ul>
								{/if}
							</li>
						{/foreach}
					</ul>
				</section>
			{/if}

			{* Licensing info *}
			{assign 'licenseTerms' $currentContext->getLocalizedData('licenseTerms')}
			{assign 'copyrightHolder' $publication->getLocalizedData('copyrightHolder')}
			{* overwriting deprecated variables *}
			{assign 'licenseUrl' $publication->getData('licenseUrl')}
			{assign 'copyrightYear' $publication->getData('copyrightYear')}

			{if $licenseTerms || $licenseUrl}
				<section>
					{if $licenseUrl}
						{if $ccLicenseBadge}
							{$ccLicenseBadge}
						{else}
							<a href="{$licenseUrl|escape}">
								{if $copyrightHolder}
									{translate|escape key="submission.copyrightStatement" copyrightHolder=$copyrightHolder copyrightYear=$copyrightYear}
								{else}
									{translate key="submission.license"}
								{/if}
							</a>
						{/if}
					{/if}
					{$licenseTerms}
				</section>
			{/if}

			{call_hook name="Templates::Article::Details"}
		</aside>

		<div class="col-lg-9 order-lg-1" id="articleMainWrapper">
			<div class="article-details-main" id="articleMain">

				{* Abstract *}
				{if $publication->getLocalizedData('abstract')}
					<section>
						<h2>{translate key="article.abstract"}</h2>
						{$publication->getLocalizedData('abstract')|strip_unsafe_html}
					</section>
				{/if}

				{* Plain language summary *}
				{if $publication->getLocalizedData('plainLanguageSummary')}
					<section>
						<h2>{translate key="submission.plainLanguageSummary"}</h2>
						{$publication->getLocalizedData('plainLanguageSummary')|strip_unsafe_html}
					</section>
				{/if}

				{* Keywords *}
				{if !empty($publication->getLocalizedData('keywords'))}
					<section>
						<h2>
							{translate key="article.subject"}
						</h2>
						<p>
							{foreach name=keywords from=$publication->getLocalizedData('keywords') item=keyword}
								<span>{$keyword.name|escape}</span>{if !$smarty.foreach.keywords.last}{translate key="common.commaListSeparator"}{/if}
							{/foreach}
						</p>
					</section>
				{/if}

				{* Article galleys *}
				{if $primaryGalleys || $jatsDownloadUrl}
					<section>
						{foreach from=$primaryGalleys item=galley}
							{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley purchaseFee=$currentJournal->getData('purchaseArticleFee') purchaseCurrency=$currentJournal->getData('currency')}
						{/foreach}
						{if $jatsDownloadUrl}
							<a class="btn btn-secondary xml" href="{$jatsDownloadUrl|escape}">
								{translate key="publication.jats.download"}
							</a>
						{/if}
					</section>
				{/if}

				{* Supplementary galleys *}
				{if $supplementaryGalleys}
					<section>
						<h2>{translate key="article.suppFiles"}</h2>
						{foreach from=$supplementaryGalleys item=galley}
							{include file="frontend/objects/galley_link.tpl" parent=$article publication=$publication galley=$galley isSupplementary="1"}
						{/foreach}
					</section>
				{/if}

				{* Author biographies *}
				{assign var="hasBiographies" value=false}
				{foreach from=$publication->getData('authors') item=author}
					{if $author->getLocalizedBiography()}
						{assign var="hasBiographies" value=true}
						{break}
					{/if}
				{/foreach}

				{if $hasBiographies}
					<hr>
					<section>
						<h2>
							{if $hasBiographies > 1}
								{translate key="submission.authorBiographies"}
							{else}
								{translate key="submission.authorBiography"}
							{/if}
						</h2>
						{foreach from=$publication->getData('authors') item=author}
							{if $author->getLocalizedBiography()}
								<h3>{$author->getFullName()|escape}</h3>
								<p>{$author->getLocalizedBiography()|strip_unsafe_html}</p>
							{/if}
						{/foreach}
					</section>
				{/if}

				{* References *}
				{if count($parsedCitations) || (string) $publication->getData('citationsRaw')}
					<hr>
					<section>
						<h2>
							{translate key="submission.citations"}
						</h2>
						{if count($parsedCitations)}
							<ol>
								{foreach from=$parsedCitations item="parsedCitation"}
									<li>{$parsedCitation->getRawCitationWithLinks()|strip_unsafe_html} {call_hook name="Templates::Article::Details::Reference" citation=$parsedCitation}</li>
								{/foreach}
							</ol>
						{else}
							<p>{$publication->getData('citationsRaw')|escape|nl2br}</p>
						{/if}
					</section>
				{/if}

				{* Public comments *}
				{if $enablePublicComments}
					<hr>
					<section id="public-comments" data-vue-root>
						<h2>{translate key="manager.userComment.comments"}</h2>
						<pkp-comments v-bind='{$userCommentsInitConfig|json_encode}'></pkp-comments>
					</section>
				{/if}

				{call_hook name="Templates::Article::Main"}

				{* Usage statistics chart*}
				{if $activeTheme->getOption('displayStats') != 'none'}
					{$activeTheme->displayUsageStatsGraph($article->getId())}
					<section class="item downloads_chart">
						<h2 class="label">
							{translate key="plugins.themes.pragma.displayStats.downloads"}
						</h2>
						<div class="value">
							<canvas class="usageStatsGraph" data-object-type="Submission" data-object-id="{$article->getId()|escape}"></canvas>
							<div class="usageStatsUnavailable" data-object-type="Submission" data-object-id="{$article->getId()|escape}">
								{translate key="plugins.themes.pragma.displayStats.noStats"}
							</div>
						</div>
					</section>
				{/if}

			</div>
		</div>

	</div>
</article>
