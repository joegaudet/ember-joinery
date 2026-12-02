import type { Message } from '@ember-joinery/primitives/i18n'

/**
 * Every string `@ember-joinery/ember` shows or announces itself, in English, for a translation
 * catalog. Its components also show `@ember-joinery/primitives/messages`' (a calendar's, a
 * slider's). An argument (`@label`, `@closeLabel`) still beats each one.
 */
export const messages = {
  appShellSkipToMain: { id: 'joinery.app-shell.skipToMain', message: 'Skip to main content' },
  appShellSidebarLabel: {
    id: 'joinery.app-shell.sidebarLabel',
    message: 'Main',
    description: "The name of an app shell's navigation landmark.",
  },
  appShellAsideLabel: {
    id: 'joinery.app-shell.asideLabel',
    message: 'Details',
    description: "The name of an app shell's aside landmark.",
  },
  breadcrumbLabel: {
    id: 'joinery.breadcrumb.styledLabel',
    message: 'breadcrumb',
    description: "The breadcrumb's name, lowercase as upstream's.",
  },
  breadcrumbMore: { id: 'joinery.breadcrumb.more', message: 'More' },
  comboboxClear: { id: 'joinery.combobox.clear', message: 'Clear' },
  comboboxShowOptions: { id: 'joinery.combobox.showOptions', message: 'Show options' },
  comboboxRemove: { id: 'joinery.combobox.remove', message: 'Remove' },
  dialogClose: { id: 'joinery.dialog.close', message: 'Close' },
  documentFileDropLabel: { id: 'joinery.document-file-drop.label', message: 'Drop files anywhere' },
  inspectorLabel: {
    id: 'joinery.inspector.label',
    message: 'Inspector',
    description: "The name of an inspector's pane, and of the sheet it becomes in a narrow layout.",
  },
  inspectorResize: { id: 'joinery.inspector.resize', message: 'Resize the inspector' },
  inspectorToggle: { id: 'joinery.inspector.toggle', message: 'Toggle Inspector' },
  navigationStackBack: { id: 'joinery.navigation-stack.back', message: 'Back' },
  paginationLabel: {
    id: 'joinery.pagination.label',
    message: 'pagination',
    description: "The pagination's name, lowercase as upstream's.",
  },
  paginationPreviousLabel: {
    id: 'joinery.pagination.previousLabel',
    message: 'Go to previous page',
  },
  paginationNextLabel: { id: 'joinery.pagination.nextLabel', message: 'Go to next page' },
  paginationPrevious: { id: 'joinery.pagination.previous', message: 'Previous' },
  paginationNext: { id: 'joinery.pagination.next', message: 'Next' },
  paginationMore: { id: 'joinery.pagination.more', message: 'More pages' },
  pullToRefreshRefreshing: {
    id: 'joinery.pull-to-refresh.refreshing',
    message: 'Refreshing',
    description: 'Announced when a pull to refresh starts.',
  },
  pullToRefreshUpdated: {
    id: 'joinery.pull-to-refresh.updated',
    message: 'Updated',
    description: 'Announced when a pull to refresh ends.',
  },
  sheetClose: { id: 'joinery.sheet.close', message: 'Close' },
  sidebarMobileTitle: { id: 'joinery.sidebar.mobileTitle', message: 'Sidebar' },
  sidebarMobileDescription: {
    id: 'joinery.sidebar.mobileDescription',
    message: 'Displays the mobile sidebar.',
  },
  sidebarToggle: { id: 'joinery.sidebar.toggle', message: 'Toggle Sidebar' },
  spinnerLabel: { id: 'joinery.spinner.label', message: 'Loading' },
  splitViewBack: { id: 'joinery.split-view.back', message: 'Back' },
  splitViewContentLabel: {
    id: 'joinery.split-view.contentLabel',
    message: 'Content',
    description: "The name of a split view's middle column, the list.",
  },
  splitViewDetailLabel: {
    id: 'joinery.split-view.detailLabel',
    message: 'Detail',
    description: "The name of a split view's last column.",
  },
  splitViewResizeContent: {
    id: 'joinery.split-view.resizeContent',
    message: 'Resize the content',
  },
  splitViewResizeSidebar: {
    id: 'joinery.split-view.resizeSidebar',
    message: 'Resize the sidebar',
  },
  splitViewSidebarLabel: {
    id: 'joinery.split-view.sidebarLabel',
    message: 'Sidebar',
    description: "The name of a split view's first column.",
  },
  splitViewToggleSidebar: { id: 'joinery.split-view.toggleSidebar', message: 'Toggle Sidebar' },
  tabBarBadge: {
    id: 'joinery.tab-bar.badge',
    message: '{count} new',
    description: "What a tab bar item's badge says: {count} is its number or text.",
  },
  tabBarBadgeDot: {
    id: 'joinery.tab-bar.badgeDot',
    message: 'New',
    description: "What a tab bar item's dot says.",
  },
  tabBarLabel: {
    id: 'joinery.tab-bar.label',
    message: 'Tabs',
    description: "The name of a tab bar's navigation landmark.",
  },
  tabBarSearch: { id: 'joinery.tab-bar.search', message: 'Search' },
} satisfies Record<string, Message>
