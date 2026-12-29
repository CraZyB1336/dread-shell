import QtQuick
import Quickshell.Io

JsonObject {
  property int layoutBase: 16

  property int sizeBase: layoutBase
  readonly property int sizeXL: sizeBase * 1.5 // 24px
  readonly property int sizeLG: sizeBase * 1.25 // 20px
  readonly property int sizeSM: sizeBase * 0.875 // 14px
  readonly property int sizeXS: sizeBase * 0.75 // 12px
  readonly property int size2XS: sizeBase * 0.5 // 8px
  readonly property int size3XS: sizeBase * 0.25 // 4px

  property int spacingBase: layoutBase
  readonly property int spacing2XL: spacingBase * 2 // 32px
  readonly property int spacingXL: spacingBase * 1.5 // 24px
  readonly property int spacingLG: spacingBase * 1.25 // 20px
  readonly property int spacingSM: spacingBase * 0.875 // 14px
  readonly property int spacingXS: spacingBase * 0.75 // 12px
  readonly property int spacing2XS: spacingBase * 0.5 // 8px
  readonly property int spacing3XS: spacingBase * 0.25 // 4px
  readonly property int spacing4XS: spacingBase * 0.125 // 2px

  property int radiusBase: layoutBase
  readonly property int radiusXS: radiusBase * 0.75 // 12px
  readonly property int radius2XS: radiusBase * 0.5 // 8px
  readonly property int radius3XS: radiusBase * 0.25 // 4px

  property int iconBase: layoutBase
  readonly property int icon3XL: iconBase * 3 // 48px
  readonly property int icon2XL: iconBase * 2 // 32px
  readonly property int iconXL: iconBase * 1.5 // 24px
  readonly property int iconLG: iconBase * 1.25 // 20px

  property int logoBase: layoutBase
  readonly property int logo2XL: logoBase * 1.75

  property int padBase: layoutBase
  readonly property int padLG: padBase * 1.25 // 20px
  readonly property int padXS: padBase * 0.75 // 12px
  readonly property int pad2XS: padBase * 0.5 // 8px
  readonly property int pad3XS: padBase * 0.25 // 4px
  readonly property int pad4XS: padBase * 0.125 // 2px

  property int fontBase: layoutBase
  readonly property int fontLG: fontBase * 1.25 // 20px
  readonly property int fontSM: fontBase * 0.875 // 14px
  readonly property int fontXS: fontBase * 0.75 // 12px

  readonly property int borderWidth: Math.max(layoutBase / 16, 1) // 1px

  // Component Sizes

  // -- AppLibrary
  readonly property int appIconTextWidth: layoutBase * 10 // 160px
  readonly property int appIconTextHeight: layoutBase * 1.5 // 24px
  readonly property int appLibraryHeight: layoutBase * 25 // 400px
  readonly property int appLibraryDefaultHeight: layoutBase * 20 // 320px
  readonly property int appLibraryColumns: 4

  // -- Clock Item Widget
  readonly property int clockWidth: layoutBase * 4 // 64px
  readonly property int clockHeight: layoutBase * 1.25 // 20px

  // -- Workspaces
  readonly property int workspaceIconSize: layoutBase
  readonly property int workspaceAmount: 10
  readonly property int workspaceSquareSize: workspaceIconSize * 0.5 // 8px
  readonly property int workspaceIconSizeFocus: workspaceIconSize * 1.25 // 20px

  // -- Audio and Network
  readonly property int audioNetColumnWidth: layoutBase * 20 // 320px

  // -- Bar
  readonly property int barHeight: layoutBase * 3 // 48px

  // -- File Explorer
  readonly property int fileExplorerWidth: layoutBase * 50
  readonly property int fileExplorerHeight: layoutBase * 25
  readonly property int sizeColumnWidth: fontBase * 3.75
  readonly property int modifiedColumnWidth: fontBase * 4.5

  // BATTERY ICON STUFF
  readonly property int percentageTopAnchor: 6
  readonly property int percentageBottomAnchor: 36
}