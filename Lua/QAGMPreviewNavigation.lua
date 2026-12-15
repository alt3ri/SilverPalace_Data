local Region = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMParsedRegion")
local Navigation = {}
local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local Style = require("Module/CommonSubModule/SubModule_QAGM/QAGMStyle")
local Search = require("Module/CommonSubModule/SubModule_QAGM/QAGMCommandSearch")

function Navigation.ApplyCatalog()
end

function Navigation:SelectNavigation(key)
  return self.ProductionState and self.ProductionState:SetNavigation(key)
end

function Navigation:SelectTab(key)
  return self.ProductionState and self.ProductionState:SetTab(key)
end

function Navigation:SetSearch(text)
  return self.ProductionState and self.ProductionState:SetSearchQuery(text)
end

local function Signature(items)
  local result = {}
  for _, item in ipairs(items) do
    result[#result + 1] = tostring(item.Key) .. ":" .. tostring(item.DisplayName)
  end
  return table.concat(result, "\n")
end

local function UpdateSelection(region, selected, horizontal)
  if region.Selected == selected then
    return
  end
  
  local function Visit(nodes)
    for _, node in ipairs(nodes or {}) do
      if node.SelectionKey then
        local active = node.SelectionKey == selected
        if node.SelectionActive ~= active then
          Visuals.Button(node.widget, horizontal and "tab" or "navigation", active)
          for _, child in ipairs(node.childs or {}) do
            if child.type == "text" and child.widget then
              child.widget:SetColorAndOpacity(Visuals.SlateColor(active and Style.SelectedText or Style.Muted))
            end
          end
          node.SelectionActive = active
        end
      end
      Visit(node.childs or node.params.childs)
    end
  end
  
  Visit(region.Nodes)
  region.Selected = selected
end

local function SyncRegion(self, key, host, items, horizontal, selected, callback)
  self.Regions = self.Regions or {}
  local region = self.Regions[key]
  if nil == region then
    host:ClearChildren()
    region = Region.New(self, host, "sizebox")
    self.Regions[key] = region
  end
  local signature = Signature(items)
  if region.Signature ~= signature then
    local nodes = {}
    for _, item in ipairs(items) do
      local itemKey = item.Key
      nodes[#nodes + 1] = {
        type = "button",
        SelectionKey = itemKey,
        params = {
          clickobject = self,
          clickcallback = function()
            return callback(self, itemKey)
          end,
          padding_bottom = horizontal and 0 or 8,
          padding_right = horizontal and 12 or 0,
          alignment_h = "Fill",
          alignment_v = "Center",
          visualRole = horizontal and "tab" or "navigation"
        },
        childs = {
          {
            type = "text",
            params = {
              context = item.DisplayName or itemKey,
              fontsize = 28,
              wraptext = false,
              fontcolor = "DCE2EC",
              padding_left = 24,
              padding_right = 24,
              padding_top = 16,
              padding_bottom = 16,
              alignment_v = "Center"
            }
          }
        }
      }
    end
    local innerType = horizontal and "horizontalbox" or "verticalbox"
    nodes = {
      {
        type = innerType,
        params = {},
        childs = nodes
      }
    }
    nodes[1].params.childs = nodes[1].childs
    if not horizontal then
      nodes = {
        {
          type = "scrollbox",
          params = {
            orientation = "vertical",
            thickness = {10, 10},
            alignment_v = "Fill",
            visibility = "visible"
          },
          childs = nodes
        }
      }
      nodes[1].params.childs = nodes[1].childs
    end
    if horizontal then
    end
    local rootParams = {
      minwidth = 260,
      minheight = horizontal and 64 or nil,
      maxheight = horizontal and 72 or nil
    }
    local ok, reason = region:Mount(nodes, rootParams)
    if not ok then
      self.LastBuildError = reason
      return false
    end
    if not horizontal then
      local fill = UE.FSlateChildSize()
      fill.SizeRule, fill.Value = UE.ESlateSizeRule.Fill, 1
      region.Root.Slot:SetSize(fill)
      local scroll = region.Nodes[1].widget
      scroll:SetAllowOverscroll(false)
      scroll:SetClipping(UE.EWidgetClipping.ClipToBounds)
    end
    region.Signature, region.Selected = signature, nil
  end
  UpdateSelection(region, selected, horizontal)
  return true
end

function Navigation:Sync()
  local preview, state = self.ExamplePreview, self.ProductionState
  if nil == preview or nil == state then
    return false
  end
  local categories = preview.Catalog and preview.Catalog.Categories or {}
  local tabs = {}
  for _, category in ipairs(categories) do
    if category.Key == state:GetNavigation() then
      tabs = category.Tabs or {}
      break
    end
  end
  local panel = self.WidgetBP.QAGMPanelInstance
  panel.ScrollBox_Header:SetScrollBarVisibility(UE.ESlateVisibility.Collapsed)
  panel.ScrollBox_Header:SetScrollbarThickness(UE.FVector2D(0, 0))
  panel.ScrollBox_Header:SetAllowOverscroll(false)
  local search = state:GetSearchState()
  local ok = SyncRegion(self, "navigation", panel.VerticalBox_Sidebar, categories, false, not search.Active and state:GetNavigation() or nil, Navigation.SelectNavigation)
  ok = SyncRegion(self, "tabs", panel.HorizontalBox_Header, tabs, true, not search.Active and state:GetTab() or nil, Navigation.SelectTab) and ok
  if search.Active then
    self.WidgetBP.QAGMCompactInstance.Text_CompactTitle:SetText(Search.Title(search.Count))
  else
    for _, tab in ipairs(tabs) do
      if tab.Key == state:GetTab() then
        self.WidgetBP.QAGMCompactInstance.Text_CompactTitle:SetText(tab.DisplayName or tab.Key)
        break
      end
    end
  end
  return ok
end

return Navigation
