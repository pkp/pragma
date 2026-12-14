{**
 * templates/frontend/components/footer.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @brief Common site frontend footer.
 *
 * @uses $isFullWidth bool Should this page be displayed without sidebars? This
 *       represents a page-level override, and doesn't indicate whether or not
 *       sidebars have been configured for the site.
 *}

<footer class="main-footer" id="pragma_content_footer">
	<div class="container">
		{if $hasSidebar}
			<div class="row" role="complementary">
				{call_hook name="Templates::Common::Sidebar"}
			</div>
			<hr>
		{/if}
		<div class="row main-footer__block">
			{if $pageFooter}
				<div class="col-md-8">
					{$pageFooter}
				</div>
			{/if}
			<div class="col-2 col-sm-1 offset-10 offset-sm-11" role="complementary">
				<a href="{url page="about" op="aboutThisPublishingSystem"}">
					<img class="img-fluid" alt="{translate key="about.aboutThisPublishingSystem"}" src="{$baseUrl}/{$brandImage}">
				</a>
			</div>
		</div>
	</div>
</footer>

{* Login modal, not used when a captcha is required to log in *}
{if !$isLoginCaptchaEnabled}
<div id="loginModal" class="modal fade" tabindex="-1" role="dialog">
	<div class="modal-dialog" role="document">
		<div class="modal-content">
			<div class="modal-body">
				<button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="{translate|escape key="common.close"}"></button>
				{include file="frontend/components/loginForm.tpl" formType = "loginModal"}
			</div>
		</div>
	</div>
</div>
{/if}

{load_script context="frontend"}
{load_vue_component_styles}

{call_hook name="Templates::Common::Footer::PageFooter"}

{* SVG icon sprite - rendered at end so all icons from page content are collected *}
{include file="frontend/components/svg-icon-sprite.blade"}

</body>
</html>
