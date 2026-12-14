<?php

/**
 * @file plugins/themes/pragma/PragmaThemePlugin.inc.php
 *
 * Copyright (c) 2014-2025 Simon Fraser University
 * Copyright (c) 2003-2025 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * @class PragmaThemePlugin
 * @ingroup plugins_themes_pragma
 *
 * @brief Pragma theme
 */

namespace APP\plugins\themes\pragma;

use APP\facades\Repo;
use APP\issue\Collector;
use APP\journal\enums\JournalContentOption;
use APP\services\NavigationMenuService;
use PKP\config\Config;
use PKP\navigationMenu\NavigationMenuItem;
use PKP\plugins\ThemePlugin;
use PKP\plugins\Hook;

class PragmaThemePlugin extends ThemePlugin
{
    public function init()
    {
        /* Additional theme options */
        // Change theme primary color
        $this->addOption('baseColour', 'FieldColor', [
            'label' => __('plugins.themes.default.option.colour.label'),
            'default' => '#A8DCDD',
        ]);

        $this->addOption('journalContentOrganization', 'FieldOptions', [
            'label' => __('manager.setup.journalContentOrganization'),
            'description' => __('manager.setup.journalContentOrganization.description'),
            'options' => JournalContentOption::getOptions(),
            'default' => JournalContentOption::default(),
        ]);

        // Add usage stats display options
        $this->addOption('displayStats', 'FieldOptions', [
            'type' => 'radio',
            'label' => __('plugins.themes.pragma.option.displayStats.label'),
            'options' => [
                [
                    'value' => 'none',
                    'label' => __('plugins.themes.pragma.option.displayStats.none'),
                ],
                [
                    'value' => 'bar',
                    'label' => __('plugins.themes.pragma.option.displayStats.bar'),
                ],
                [
                    'value' => 'line',
                    'label' => __('plugins.themes.pragma.option.displayStats.line'),
                ],
            ],
            'default' => 'none',
        ]);

        $baseColour = $this->getSixDigitColour($this->getOption('baseColour')) ?? '#A8DCDD'; // pkp/pkp-lib#11974

        $additionalLessVariables = [];
        if ($baseColour !== '#A8DCDD') {
            $additionalLessVariables[] = '@primary-colour:' . $baseColour . ';';
            $additionalLessVariables[] = '@secondary-colour: darken(@primary-colour, 50%);';
        }

        // Update contrast colour based on primary colour
        if ($this->isColourDark($baseColour)) {
            $additionalLessVariables[] = '
				@contrast-colour: rgba(255, 255, 255, 0.95);
				@secondary-contrast-colour: rgba(255, 255, 255, 0.75);
				@tertiary-contrast-colour: rgba(255, 255, 255, 0.65);
			';
        }

        // Add navigation menu areas for this theme
        $this->addMenuArea(['primary', 'user']);

        // Adding styles (JQuery UI, Bootstrap, Tag-it)
        $this->addStyle('app-css', 'resources/dist/app.min.css');
        $this->addStyle('stylesheet', 'resources/less/import.less');
        $this->modifyStyle('stylesheet', ['addLessVariables' => join("\n", $additionalLessVariables)]);

        // Adding scripts (JQuery, Popper, Bootstrap, JQuery UI, Tag-it, Theme's JS)
        $this->addScript('app-js', 'resources/dist/app.min.js');

        // Styles for HTML galleys
        $this->addStyle('htmlGalley', 'resources/less/import.less', ['contexts' => 'htmlGalley']);
        $this->modifyStyle('htmlGalley', ['addLessVariables' => join("\n", $additionalLessVariables)]);

        Hook::add('TemplateManager::display', $this->addSiteWideData(...));
        Hook::add('TemplateManager::display', $this->addIndexJournalData(...));
        Hook::add('TemplateManager::display', $this->checkCurrentPage(...));

        // Give the Vue components on the article page the theme's button and form styles
        Hook::add('TemplateManager::display', [$this, 'addVueComponentStyles']);
    }

    /**
     * Get the display name of this theme
     * @return string
     */
    public function getDisplayName(): string
    {
        return __('plugins.themes.pragma.name');
    }

    /**
     * Get the description of this plugin
     * @return string
     */
    public function getDescription(): string
    {
        return __('plugins.themes.pragma.description');
    }

    /** @see ThemePlugin::saveOption */
    public function saveOption($name, $value, $contextId = null) {
        // Validate the base colour setting value.
        if ($name == 'baseColour') $value = $this->getSixDigitColour($value); // pkp/pkp-lib#11974
        parent::saveOption($name, $value, $contextId);
    }

    /**
     * Get a hex colour in its six-digit form, expanding a three-digit one
     * (#fff to #ffffff), as isColourDark() only reads six digits
     *
     * @return ?string The colour, or null if it isn't a three- or six-digit hex colour
     */
    private function getSixDigitColour(mixed $colour): ?string
    {
        if (!is_string($colour) || !preg_match('/^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/D', $colour)) {
            return null;
        }
        return strlen($colour) === 4
            ? '#' . $colour[1] . $colour[1] . $colour[2] . $colour[2] . $colour[3] . $colour[3]
            : $colour;
    }

    /**
     * @param $hookname string
     * @param $args array
     */
    public function addSiteWideData($hookname, $args)
    {
        $templateMgr = $args[0];

        $request = $this->getRequest();
        $journal = $request->getJournal();
        $baseColour = $this->getSixDigitColour($this->getOption('baseColour')) ?? '#A8DCDD'; // pkp/pkp-lib#11974

        if (!defined('SESSION_DISABLE_INIT')) {
            // Check locales
            if ($journal) {
                $locales = $journal->getSupportedLocaleNames();
            } else {
                $locales = $request->getSite()->getSupportedLocaleNames();
            }

            // Load login form
            $loginUrl = $request->url(null, 'login', 'signIn');
            if (Config::getVar('security', 'force_login_ssl')) {
                $loginUrl = preg_replace('/^http:/u', 'https:', $loginUrl);
            }

            // The login modal can't display the captcha, which is only loaded on the login page
            $isLoginCaptchaEnabled = (Config::getVar('captcha', 'recaptcha') && Config::getVar('captcha', 'captcha_on_login'))
                || (Config::getVar('captcha', 'altcha') && Config::getVar('captcha', 'altcha_on_login'));

            $templateMgr->assign([
                'languageToggleLocales' => $locales,
                'loginUrl' => $loginUrl,
                'baseColour' => $baseColour,
                'isLoginCaptchaEnabled' => $isLoginCaptchaEnabled,
            ]);
        }
    }

    /**
     * @param $hookname string
     * @param $args array
     */
    public function addIndexJournalData($hookname, $args)
    {
        $templateMgr = $args[0];
        $template = $args[1];

        if ($template !== 'frontend/pages/indexJournal.tpl') {
            return false;
        }

        $contextId = $this->getRequest()->getContext()->getId();

        $recentIssuesWithCurrent = Repo::issue()->getCollector()
            ->filterByContextIds([$contextId])
            ->filterByPublished(true)
            ->limit(4)
            ->orderBy(Collector::ORDERBY_PUBLISHED_ISSUES)
            ->getMany();

        $currentIssue = Repo::issue()->getCurrent($contextId);

        // Exclude the current issue from the list
        $recentIssues = [];
        if ($currentIssue) {
            foreach ($recentIssuesWithCurrent as $issue) {
                if ($issue->getId() !== $currentIssue->getId()) {
                    $recentIssues[] = $issue;
                }
            }
        }

        $templateMgr->assign('recentIssues', $recentIssues);
    }


    /**
     * @param $hookname string
     * @param $args array
     */
    public function checkCurrentPage($hookname, $args)
    {
        $templateMgr = $args[0];
        // TODO check the issue with multiple calls of the hook on settings/website
        if (!isset($templateMgr->registered_plugins["function"]["pragma_item_active"])) {
            $templateMgr->registerPlugin('function', 'pragma_item_active', [$this, 'isActiveItem']);
        }
    }

    /**
     * @param $params array
     * @param $smarty Smarty_Internal_Template
     * @return string
     */
    public function isActiveItem($params, $smarty)
    {
        $navigationMenuItem = $params['item'];
        $emptyMarker = '';
        $activeMarker = ' active';

        // Get URL of the current page
        $request = $this->getRequest();
        $currentUrl = $request->getCompleteUrl();
        $currentPage = $request->getRequestedPage();

        if (!($navigationMenuItem instanceof NavigationMenuItem && $navigationMenuItem->getIsDisplayed())) {
            if (is_string($navigationMenuItem)) {
                $navigationMenuItemIndex = preg_replace('/index$/', '', $navigationMenuItem);
                $navigationMenuItemSlash = preg_replace('/\/index$/', '', $navigationMenuItem);
                if ($navigationMenuItem == $currentUrl || $navigationMenuItemIndex == $currentUrl || $navigationMenuItemSlash == $currentUrl) {
                    return $activeMarker;
                } else {
                    return $emptyMarker;
                }
            } else {
                return $emptyMarker;
            }
        }

        // Do not add an active marker if it's a dropdown menu
        if ($navigationMenuItem->getIsChildVisible()) {
            return $emptyMarker;
        }

        // Retrieve URL and its components for a menu item
        $itemUrl = $navigationMenuItem->getUrl();

        // Check whether menu item points to the current page
        $context = $request->getContext();
        if ($context) {
            $currentIssue = Repo::issue()->getCurrent($context->getId());
            if ($navigationMenuItem->getType() === NavigationMenuService::NMI_TYPE_CURRENT) {
                $issue = $smarty->getTemplateVars('issue');
                if ($issue && $currentIssue && ($issue->getId() === $currentIssue->getId()) && $currentPage == "issue") {
                    return $activeMarker;
                }
            }
        }

        if ($currentUrl === $itemUrl) {
            return $activeMarker;
        }

        return $emptyMarker;
    }

    /**
     * Give the Vue components on the article page the theme's button and form styles
     *
     * @param string $hookName TemplateManager::display
     * @param array $args [TemplateManager, string $template, ?string $output]
     */
    public function addVueComponentStyles(string $hookName, array $args): bool
    {
        if ($args[1] === 'frontend/pages/article.tpl') {
            $args[0]->addVueComponentStyles([
                'PkpCommentsNewSubmit' => ['root' => 'btn btn-primary'],
                'PkpCommentsNewInput' => ['PkpTextarea' => ['element' => 'form-control', 'label' => 'visually-hidden']],
                'PkpCommentsLogInto' => ['root' => 'btn btn-primary'],
                'PkpCommentsShowMore' => ['root' => 'btn btn-secondary'],
                'PkpCommentReportDialogReasonInput' => ['PkpTextarea' => ['element' => 'form-control']],
                'PkpDialog' => ['PkpButton' => ['root' => 'btn btn-secondary']],
            ]);
        }
        return Hook::CONTINUE;
    }
}
