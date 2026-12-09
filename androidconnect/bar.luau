--!nonstrict
local lastVisible, lastGlyph, lastColor, lastText, lastTooltip = nil, nil, nil, nil, nil
local function render()
  local status = noctalia.state.get("status") or {}
  local preferences = noctalia.state.get("preferences") or {}
  local connected = status.serial and status.serial ~= ""
  local battery = nil
  local name = noctalia.tr("title")
  local names = status.names or {}
  for _, device in status.adb or {} do
    if device.serial == status.serial then name = names["adb:" .. device.serial] or device.name end
  end
  for _, device in status.kde or {} do
    if device.id == status.selectedKde then
      name = names["kde:" .. device.id] or device.name
      if device.reachable and device.paired then
        connected = true
        if device.battery and device.battery >= 0 then battery = device.battery end
      end
    end
  end
  local visible = not preferences.hide or connected == true
  local glyph = if connected then "device-mobile" else "device-mobile-off"
  local color = preferences.color or "primary"
  local text = if battery and not barWidget.isVertical() then `{battery}%` else ""
  local tooltip = name .. "\n" .. noctalia.tr(if connected then "status.connected" else "status.disconnected")
  if visible ~= lastVisible then lastVisible = visible; barWidget.setVisible(visible) end
  if glyph ~= lastGlyph then lastGlyph = glyph; barWidget.setGlyph(glyph) end
  if color ~= lastColor then lastColor = color; barWidget.setGlyphColor(color) end
  if text ~= lastText then lastText = text; barWidget.setText(text) end
  if tooltip ~= lastTooltip then lastTooltip = tooltip; barWidget.setTooltip(tooltip) end
end

noctalia.state.watch("status", render)
noctalia.state.watch("preferences", render)
-- barWidget.isVertical() wrongly reports true when called from update(), which
-- blanked the battery text on every tick. Render only from state watchers.
function update() end
function onClick() noctalia.togglePanel("demencia89/androidconnect:panel") end
function onRightClick() noctalia.openSettings() end
render()
