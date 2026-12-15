local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_QAGM_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Compact_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Compact_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Compact_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Compact_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Compact_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_WindowOperations_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_WindowOperations_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_WindowOperations_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_WindowOperations_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_WindowOperations_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_WindowOperations_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_WindowOperations_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_WindowOperations_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMParserContentHost_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMParserContentHost_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMParserContentHost_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMParserContentHost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Description_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Description_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Header_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Header_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Header_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Header_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_Header_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_Header_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_Header_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_Header_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Sidebar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_Sidebar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_Sidebar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_Sidebar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_MainContent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_MainContent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_MainContent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_MainContent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_MainPanelSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_MainPanelSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_MainPanelSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_MainPanelSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.MacroTreeMounted = false
  self.MacroProjection = nil
  self.Catalog = nil
  self.NavigationItems = {}
  self.CurrentTabs = {}
  self.VisibleCommands = {}
  self.NavigationWidgets = {}
  self.TabWidgets = {}
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Close, "action", "normal", true)
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Compact, "action", "normal", true)
  Roles.ApplyText(self.WidgetBP and self.WidgetBP.Text_Title, "title", "normal")
  Roles.ApplyText(self.WidgetBP and self.WidgetBP.Text_Description, "description", "normal")
end

function c_UMG_QAGM_Panel:SetViewModel(viewModel)
  self.ViewModel = viewModel
end

local function SetWidgetLabel(controller, method, key, label, selected)
  if nil == controller then
    return
  end
  controller[key] = label
  if type(controller[method]) == "function" then
    controller[method](controller, label)
  end
  if "function" == type(controller.SetSelected) then
    controller:SetSelected(selected)
  end
end

function c_UMG_QAGM_Panel:SetNavigationWidgets(widgets)
  self.NavigationWidgets = type(widgets) == "table" and widgets or {}
  self:RefreshNavigationWidgets()
end

function c_UMG_QAGM_Panel:SetTabWidgets(widgets)
  self.TabWidgets = type(widgets) == "table" and widgets or {}
  self:RefreshTabWidgets()
end

function c_UMG_QAGM_Panel:RefreshNavigationWidgets()
  for index, item in ipairs(self.NavigationItems or {}) do
    local controller = self.NavigationWidgets[index]
    SetWidgetLabel(controller, "SetLabel", "NavigationKey", item.Key, item.Selected == true)
    if nil ~= controller then
      controller:SetLabel(item.DisplayName)
    end
  end
end

function c_UMG_QAGM_Panel:RefreshTabWidgets()
  for index, item in ipairs(self.CurrentTabs or {}) do
    local controller = self.TabWidgets[index]
    SetWidgetLabel(controller, "SetLabel", "TabKey", item.Key, item.Selected == true)
    if nil ~= controller then
      controller:SetLabel(item.DisplayName)
    end
  end
end

function c_UMG_QAGM_Panel:SetCatalog(snapshot)
  self.Catalog = snapshot
  if self.ViewModel ~= nil and type(self.ViewModel.SetCatalog) == "function" then
    self.ViewModel:SetCatalog(snapshot)
  end
  self.NavigationItems = {}
  for _, category in ipairs(snapshot and snapshot.Categories or {}) do
    self.NavigationItems[#self.NavigationItems + 1] = {
      Key = category.Key,
      DisplayName = category.DisplayName,
      Selected = false
    }
  end
  local selected = self.CurrentNavigation and self.CurrentNavigation.Key
  if self.ViewModel and "function" == type(self.ViewModel.GetNavigation) then
    selected = self.ViewModel:GetNavigation()
  end
  selected = selected or self.NavigationItems[1] and self.NavigationItems[1].Key
  self:SelectNavigation(selected)
  return self.NavigationItems
end

function c_UMG_QAGM_Panel:SelectNavigation(key)
  local category = self.Catalog and self.Catalog.CategoryByKey and self.Catalog.CategoryByKey[key] or nil
  if nil == category then
    return false
  end
  if nil ~= self.ViewModel and type(self.ViewModel.SelectNavigation) == "function" and not self.ViewModel:SelectNavigation(category.Key) then
    return false
  end
  for _, item in ipairs(self.NavigationItems) do
    item.Selected = item.Key == category.Key
  end
  self.CurrentNavigation = category
  self.CurrentTabs = {}
  for _, tab in ipairs(category.Tabs or {}) do
    self.CurrentTabs[#self.CurrentTabs + 1] = {
      Key = tab.Key,
      DisplayName = tab.DisplayName,
      Selected = false
    }
  end
  local selectedTab
  if self.ViewModel and "function" == type(self.ViewModel.GetTab) then
    selectedTab = self.ViewModel:GetTab()
  end
  selectedTab = selectedTab or self.CurrentTabs[1] and self.CurrentTabs[1].Key
  self:RefreshNavigationWidgets()
  self:SelectTab(selectedTab)
  return true
end

function c_UMG_QAGM_Panel:SelectTab(key)
  local category = self.CurrentNavigation
  local tab = category and category.TabByKey and category.TabByKey[key] or nil
  if nil == tab then
    return false
  end
  if nil ~= self.ViewModel and type(self.ViewModel.SelectTab) == "function" and not self.ViewModel:SelectTab(tab.Key) then
    return false
  end
  for _, item in ipairs(self.CurrentTabs) do
    item.Selected = item.Key == tab.Key
  end
  self.CurrentTab = tab
  self.VisibleCommands = tab.Commands or {}
  self:RefreshTabWidgets()
  if "function" == type(self.OnSelectionChanged) then
    self:OnSelectionChanged(category.Key, tab.Key, self.VisibleCommands)
  end
  return true
end

function c_UMG_QAGM_Panel:GetSelectionSnapshot()
  return {
    CategoryKey = self.CurrentNavigation and self.CurrentNavigation.Key,
    TabKey = self.CurrentTab and self.CurrentTab.Key,
    Commands = self.VisibleCommands or {}
  }
end

function c_UMG_QAGM_Panel:BindNavigationSelection(key)
  return self:SelectNavigation(key)
end

function c_UMG_QAGM_Panel:BindTabSelection(key)
  return self:SelectTab(key)
end

function c_UMG_QAGM_Panel:SetMacroProjection(projection, host)
  if self.WidgetBP == nil or nil == self.WidgetBP.QAGMParserContentHost then
    self.MacroTreeMounted = false
    return false, "QAGMParserContentHost is missing"
  end
  if type(projection) ~= "table" then
    self.MacroTreeMounted = false
    return false, "macro projection must be a table"
  end
  self.MacroProjection = projection
  self.MacroTreeMounted = true
  if type(host) == "function" then
    local ok, result = pcall(host, self.WidgetBP.QAGMParserContentHost, projection)
    if not ok or false == result then
      self.MacroTreeMounted = false
      return false, result or "example parser host rejected projection"
    end
  end
  self:RefreshCommandWidgets()
  return true
end

function c_UMG_QAGM_Panel:SetWindowInteraction(controller)
  self.WindowInteraction = controller
end

function c_UMG_QAGM_Panel:SetCommandWidgets(widgets)
  self.CommandWidgets = type(widgets) == "table" and widgets or {}
  return self:RefreshCommandWidgets()
end

function c_UMG_QAGM_Panel:RefreshCommandWidgets()
  for index, card in ipairs(self.CommandWidgets or {}) do
    local item = self.MacroProjection and self.MacroProjection[index]
    if nil ~= item and type(card.SetProjection) == "function" then
      card:SetProjection(item)
    end
    if "function" == type(card.NormalizeCardHitTestLayer) then
      card:NormalizeCardHitTestLayer()
    end
  end
  return self.MacroTreeMounted == true
end

local function Invoke(self, name, ...)
  local callback = self[name]
  if type(callback) == "function" then
    return callback(self, ...)
  end
end

function c_UMG_QAGM_Panel:BindEvent_Button_Close_OnClicked()
  return Invoke(self, "OnClose")
end

function c_UMG_QAGM_Panel:BindEvent_Button_Compact_OnClicked()
  return Invoke(self, "OnCompact")
end

function c_UMG_QAGM_Panel:OnUnInitialize()
  self.CommandWidgets = nil
  self.WindowInteraction = nil
  self.MacroProjection = nil
  self.MacroTreeMounted = false
  self.Catalog = nil
  self.NavigationItems = {}
  self.CurrentTabs = {}
  self.VisibleCommands = {}
  self.NavigationWidgets = {}
  self.TabWidgets = {}
end

function c_UMG_QAGM_Panel:OnShow()
end

function c_UMG_QAGM_Panel:OnHidden()
end

return c_UMG_QAGM_Panel
