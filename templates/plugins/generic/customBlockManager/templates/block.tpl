{**
 * plugins/generic/customBlockManager/templates/block.tpl
 *
 * Copyright (c) 2014-2020 Simon Fraser University
 * Copyright (c) 2003-2020 John Willinsky
 * Distributed under the GNU GPL v3. For full terms see the file docs/COPYING.
 *
 * Sidebar custom block.
 *
 *}
<div class="col-md-3" id="{$customBlockId|escape}">
	<h2{if !$showName} class="visually-hidden"{/if}>{$customBlockTitle|escape}</h2>
	{$customBlockContent}
</div>
