local c_UMG_BattleTutorialInfo_ElementAbnormal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local InactiveTitleColor = "#242424FF"

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Element_Gravity_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Gravity_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Gravity_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Gravity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Corrosion_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Corrosion_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Corrosion_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Fire_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Fire_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Fire_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Radiation_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Radiation_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Radiation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Thunder_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Thunder_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Thunder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Ice_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Ice_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Ice_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_Overlay_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_Overlay_Activation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_icon_ElementActivation_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Element_Burst_Overlay_Highestlevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Burst_TextBlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_links_Burst_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Element_Silver_Overlay_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Text_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_130_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.EntryButtonBinds = {}
  self.ElementList = nil
  self.SelectedEntryIndex = -1
  self.IsUseNavigation = false
  self:GetIconLoader()
  self:BindElementListDelegates()
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Title_Text", 1700001002)
  self:SetWidgetLuaBindingLocalizedText("SPTextBlock_130_Text", 1700001001)
  self:SetWidgetLuaBindingLocalizedText("TextBlock_Text_Text", 1700001003)
  if _SP.GameSettingSystem then
    self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
    self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnShow()
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnHidden()
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnUnInitialize()
  self:UnbindElementListDelegates()
  self:ClearEntryButtonBinds()
  self:CancelAllLoadIcon()
  if self.InputDeviceChangedHandle and _SP.GameSettingSystem then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:BindElementListDelegates()
  if self.ElementListInitHandle then
    return
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.Element_Entry
  if nil == ListWidget or nil == ListWidget.BP_OnEntryInitialized or nil == ListWidget.BP_OnEntryReleased then
    return
  end
  self.ElementListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryInitialized, self, self.OnElementEntryInitialized)
  self.ElementListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryReleased, self, self.OnElementEntryReleased)
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:UnbindElementListDelegates()
  if self.ElementListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ElementListInitHandle)
    self.ElementListInitHandle = nil
  end
  if self.ElementListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ElementListReleaseHandle)
    self.ElementListReleaseHandle = nil
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:ClearEntryButtonBinds()
  if self.EntryButtonBinds == nil then
    return
  end
  for Index, Bind in pairs(self.EntryButtonBinds) do
    if Bind then
      if Bind.OnClicked then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind.OnClicked)
      end
      if Bind.OnHovered then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind.OnHovered)
      end
      if Bind.OnUnhovered then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind.OnUnhovered)
      end
    end
    self.EntryButtonBinds[Index] = nil
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.IsUseNavigation = true
  else
    self.IsUseNavigation = false
  end
  if self.IsUseNavigation then
    return
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.Element_Entry
  if nil == ListWidget or nil == ListWidget.GetListItems then
    return
  end
  local Num = ListWidget:GetListItems()
  if type(Num) ~= "number" then
    return
  end
  for Index = 1, Num do
    local Widget = ListWidget:GetEntryWidgetFromItem(Index - 1)
    if Widget and Widget.Oly_Focus then
      Widget.Oly_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnElementEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local Info = self.ElementList and self.ElementList[TableIndex]
  if nil == Widget or nil == Info or nil == Info.Priority or Info.Priority <= 0 then
    return
  end
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Hidden = UE.ESlateVisibility.Collapsed
  if Widget.Oly_Focus then
    local FocusVisibility = Hidden
    if self.SelectedEntryIndex == TableIndex and self.IsUseNavigation then
      FocusVisibility = Visible
    end
    Widget.Oly_Focus:SetVisibility(FocusVisibility)
  end
  local IconInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Info.Priority)
  local AbnormalInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ElementAbnormalUI, Info.Priority)
  if IconInfo and IconInfo.ElementIcon and IconInfo.ElementIcon ~= "" then
    self:LoadIcon(IconInfo.ElementIcon, self, self.OnEntryIconLoaded, TableIndex)
  end
  if Widget.Image_ElementIcon then
    local ColorHex = InactiveTitleColor
    if Info.Active and IconInfo and IconInfo.Color and "" ~= IconInfo.Color then
      ColorHex = IconInfo.Color .. "FF"
    end
    Widget.Image_ElementIcon:SetColorAndOpacity(_SP.UIUtil.HexToFLinearColor(ColorHex))
  end
  if Widget.TextBlock_Level then
    Widget.TextBlock_Level:SetVisibility(Hidden)
  end
  if AbnormalInfo then
    local Desc = ""
    if AbnormalInfo.Desc then
      Desc = _SP.MultiLanguageManager:GetLanguageTransData(AbnormalInfo.Desc) or ""
    end
    if Widget.TextBlock_Title then
      Widget.TextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AbnormalInfo.Name) or "")
    end
    if Widget.Text_Content then
      Widget.Text_Content:SetText(Desc)
    end
    if Widget.Text_Content_grey then
      Widget.Text_Content_grey:SetText(Desc)
    end
  end
  self:ApplyEntryActiveState(Widget, Info.Active)
  local ClickArea = Widget.Btn_ClickArea
  if nil == ClickArea then
    if not self.EntryClickMissingLogged then
      self.EntryClickMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_ElementAbnormal:OnElementEntryInitialized Btn_ClickArea nil")
    end
    return
  end
  self.EntryButtonBinds[TableIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickArea.OnClicked, self, self.OnElementEntryClicked, TableIndex),
    OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickArea.OnHovered, self, self.OnElementEntryHovered, TableIndex),
    OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickArea.OnUnhovered, self, self.OnElementEntryUnhovered, TableIndex)
  }
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnElementEntryReleased(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local Bind = self.EntryButtonBinds and self.EntryButtonBinds[TableIndex]
  if nil == Bind then
    return
  end
  if Bind.OnClicked then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind.OnClicked)
  end
  if Bind.OnHovered then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind.OnHovered)
  end
  if Bind.OnUnhovered then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Bind.OnUnhovered)
  end
  self.EntryButtonBinds[TableIndex] = nil
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnElementEntryClicked(DelegateID, Index)
  local Info = self.ElementList and self.ElementList[Index]
  if nil == Info then
    return
  end
  self.SelectedEntryIndex = Index
  local AbnormalInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ElementAbnormalUI, Info.Priority)
  if nil == AbnormalInfo or type(AbnormalInfo.Annotation) ~= "table" then
    return
  end
  local Params = {}
  for _, AnnotationID in pairs(AbnormalInfo.Annotation) do
    Params[#Params + 1] = {
      ID = AnnotationID,
      Params = {}
    }
  end
  if nil == _SP.SystemFunctionController then
    return
  end
  _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {
    "BattleTutorialInfoUI"
  })
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnElementEntryHovered(DelegateID, Index)
  local ListWidget = self.WidgetBP and self.WidgetBP.Element_Entry
  if nil == ListWidget then
    return
  end
  if self.SelectedEntryIndex and self.SelectedEntryIndex > 0 then
    local OldWidget = ListWidget:GetEntryWidgetFromItem(self.SelectedEntryIndex - 1)
    if OldWidget and OldWidget.Oly_Focus then
      OldWidget.Oly_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.SelectedEntryIndex = Index
  local Widget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if nil == Widget or nil == Widget.RTB_GamepadTip or not self.IsUseNavigation then
    return
  end
  local TipVisibility = UE.ESlateVisibility.Collapsed
  if self:EntryHasAnnotation(Index) then
    TipVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  Widget.RTB_GamepadTip:SetVisibility(TipVisibility)
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnElementEntryUnhovered(DelegateID, Index)
end

local ElementRouletteSlots = {
  {
    Priority = 1,
    Widget = "Element_Fire",
    OverlayCommon = "Element_Fire_Overlay_Common_Visibility",
    OverlayActivation = "Element_Fire_Overlay_Activation_Visibility",
    OverlayHighest = "Element_Fire_Overlay_Highestlevel_Visibility",
    OverlayLevel = "Element_Fire_Overlay_level_Visibility",
    LevelText = "Element_Fire_TextBlock_Level_Text",
    LinkVisibility = "Image_links_Fire_Visibility",
    ActivationColor = "Element_Fire_icon_ElementActivation_ColorAndOpacity"
  },
  {
    Priority = 2,
    Widget = "Element_Ice",
    OverlayCommon = "Element_Ice_Overlay_Common_Visibility",
    OverlayActivation = "Element_Ice_Overlay_Activation_Visibility",
    OverlayHighest = "Element_Ice_Overlay_Highestlevel_Visibility",
    OverlayLevel = "Element_Ice_Overlay_level_Visibility",
    LevelText = "Element_Ice_TextBlock_Level_Text",
    LinkVisibility = "Image_links_Ice_Visibility",
    ActivationColor = "Element_Ice_icon_ElementActivation_ColorAndOpacity"
  },
  {
    Priority = 3,
    Widget = "Element_Thunder",
    OverlayCommon = "Element_Thunder_Overlay_Common_Visibility",
    OverlayActivation = "Element_Thunder_Overlay_Activation_Visibility",
    OverlayHighest = "Element_Thunder_Overlay_Highestlevel_Visibility",
    OverlayLevel = "Element_Thunder_Overlay_level_Visibility",
    LevelText = "Element_Thunder_TextBlock_Level_Text",
    LinkVisibility = "Image_links_Thunder_Visibility",
    ActivationColor = "Element_Thunder_icon_ElementActivation_ColorAndOpacity"
  },
  {
    Priority = 4,
    Widget = "Element_Gravity",
    OverlayCommon = "Element_Gravity_Overlay_Common_Visibility",
    OverlayActivation = "Element_Gravity_Overlay_Activation_Visibility",
    OverlayHighest = "Element_Gravity_Overlay_Highestlevel_Visibility",
    OverlayLevel = "Element_Gravity_Overlay_level_Visibility",
    LevelText = "Element_Gravity_TextBlock_Level_Text",
    LinkVisibility = "Image_links_Gravity_Visibility",
    ActivationColor = "Element_Gravity_icon_ElementActivation_ColorAndOpacity"
  },
  {
    Priority = 5,
    Widget = "Element_Radiation",
    OverlayCommon = "Element_Radiation_Overlay_Common_Visibility",
    OverlayActivation = "Element_Radiation_Overlay_Activation_Visibility",
    OverlayHighest = "Element_Radiation_Overlay_Highestlevel_Visibility",
    OverlayLevel = "Element_Radiation_Overlay_level_Visibility",
    LevelText = "Element_Radiation_TextBlock_Level_Text",
    LinkVisibility = "Image_links_Radiation_Visibility",
    ActivationColor = "Element_Radiation_icon_ElementActivation_ColorAndOpacity"
  },
  {
    Priority = 6,
    Widget = "Element_Corrosion",
    OverlayCommon = "Element_Corrosion_Overlay_Common_Visibility",
    OverlayActivation = "Element_Corrosion_Overlay_Activation_Visibility",
    OverlayHighest = "Element_Corrosion_Overlay_Highestlevel_Visibility",
    OverlayLevel = "Element_Corrosion_Overlay_level_Visibility",
    LevelText = "Element_Corrosion_TextBlock_Level_Text",
    LinkVisibility = "Image_links_Corrosion_Visibility",
    ActivationColor = "Element_Corrosion_icon_ElementActivation_ColorAndOpacity"
  },
  {
    Priority = 7,
    Widget = "Element_Burst",
    OverlayCommon = "Element_Burst_Overlay_Common_Visibility",
    OverlayActivation = "Element_Burst_Overlay_Activation_Visibility",
    OverlayHighest = "Element_Burst_Overlay_Highestlevel_Visibility",
    OverlayLevel = "Element_Burst_Overlay_level_Visibility",
    LevelText = "Element_Burst_TextBlock_Level_Text",
    LinkVisibility = "Image_links_Burst_Visibility",
    ActivationColor = "Element_Burst_icon_ElementActivation_ColorAndOpacity"
  }
}
local SilverIconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_ElementAbnormal.icon_title_ElementAbnormal"
local ActiveTitleColor = "#FFF6CAFF"

function c_UMG_BattleTutorialInfo_ElementAbnormal:Refresh()
  self:BindElementListDelegates()
  local UISystem = self:GetSubModuleSystem("BattleTutorialInfoUISystem")
  local ElementList = UISystem and UISystem:GetElementList() or nil
  if nil == ElementList then
    ElementList = {}
  end
  self.ElementList = ElementList
  self.SelectedEntryIndex = -1
  self:ApplyRoulette(ElementList)
  self:ApplySilverIcon()
  local ListWidget = self.WidgetBP and self.WidgetBP.Element_Entry
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo element refresh count=%d listNil=%s", #ElementList, tostring(nil == ListWidget))
  if nil == ListWidget then
    if not self.ElementEntryMissingLogged then
      self.ElementEntryMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_ElementAbnormal:Refresh Element_Entry nil")
    end
    return
  end
  ListWidget:BP_SetListItems(#ElementList)
  if ListWidget.PlayAnimationByOrder then
    ListWidget:PlayAnimationByOrder(0.1)
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:ApplyRoulette(ElementList)
  local InfoByPriority = {}
  for Index = 1, #ElementList do
    local Info = ElementList[Index]
    if Info and Info.Priority then
      InfoByPriority[Info.Priority] = Info
    end
  end
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Hidden = UE.ESlateVisibility.Collapsed
  for _, Slot in ipairs(ElementRouletteSlots) do
    local Info = InfoByPriority[Slot.Priority]
    local CommonVisibility = Visible
    local ActiveVisibility = Hidden
    local bActive = nil ~= Info and Info.Active == true
    if bActive then
      CommonVisibility = Hidden
      ActiveVisibility = Visible
    end
    self:SetWidgetLuaBindingValue(Slot.OverlayCommon, CommonVisibility)
    self:SetWidgetLuaBindingValue(Slot.OverlayActivation, ActiveVisibility)
    self:SetWidgetLuaBindingValue(Slot.OverlayHighest, ActiveVisibility)
    self:SetWidgetLuaBindingValue(Slot.OverlayLevel, Hidden)
    self:SetWidgetLuaBindingValue(Slot.LevelText, "")
    self:SetWidgetLuaBindingValue(Slot.LinkVisibility, Hidden)
    self:ApplyElementIcon(Slot, bActive)
  end
end

local HighestLevelColorWidgets = {
  "Image_Decorate01",
  "Image_Decorate02",
  "Image_FX_HighestLevel_1",
  "Image_FX_HighestLevel_2",
  "Image_FX_HighestLevel_3"
}

local function ApplyHighestLevelColor(ElementWidget, LinearColor)
  if nil == ElementWidget or nil == LinearColor then
    return
  end
  for Index = 1, #HighestLevelColorWidgets do
    local Image = ElementWidget[HighestLevelColorWidgets[Index]]
    if Image and Image.SetColorAndOpacity then
      Image:SetColorAndOpacity(LinearColor)
    end
  end
end

local function SetNamedWidgetVisibility(Widget, WidgetName, Visibility)
  local Child = Widget and Widget[WidgetName]
  if Child and Child.SetVisibility then
    Child:SetVisibility(Visibility)
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:ApplyElementIcon(Slot, bActive)
  if nil == Slot or nil == Slot.Widget or nil == Slot.Priority then
    return
  end
  local IconInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, Slot.Priority)
  local ElementWidget = self.WidgetBP and self.WidgetBP[Slot.Widget]
  if nil == IconInfo or nil == ElementWidget then
    return
  end
  SetNamedWidgetVisibility(ElementWidget, "Image_Decorate03", UE.ESlateVisibility.Collapsed)
  if bActive and IconInfo.Color and IconInfo.Color ~= "" then
    local LinearColor = _SP.UIUtil.HexToFLinearColor(IconInfo.Color .. "FF")
    if nil ~= Slot.ActivationColor then
      self:SetWidgetLuaBindingValue(Slot.ActivationColor, LinearColor)
    end
    ApplyHighestLevelColor(ElementWidget, LinearColor)
  end
  if IconInfo.ElementIcon and "" ~= IconInfo.ElementIcon then
    self:LoadIcon(IconInfo.ElementIcon, self, self.OnElementIconLoaded, ElementWidget)
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:ApplySilverIcon()
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Hidden = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Element_Silver_Overlay_level_Visibility", Hidden)
  local SilverWidget = self.WidgetBP and self.WidgetBP.Element_Silver
  if nil == SilverWidget then
    return
  end
  SetNamedWidgetVisibility(SilverWidget, "Overlay_Common", Visible)
  SetNamedWidgetVisibility(SilverWidget, "Overlay_Activation", Visible)
  SetNamedWidgetVisibility(SilverWidget, "Overlay_Highestlevel", Visible)
  SetNamedWidgetVisibility(SilverWidget, "Overlay_level", Hidden)
  SetNamedWidgetVisibility(SilverWidget, "Image_Decorate03", Visible)
  ApplyHighestLevelColor(SilverWidget, _SP.UIUtil.HexToFLinearColor("000000FF"))
  self:LoadIcon(SilverIconPath, self, self.OnElementIconLoaded, SilverWidget)
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnElementIconLoaded(Texture, ElementWidget)
  if nil == Texture or nil == ElementWidget then
    return
  end
  if ElementWidget.icon_GreyElement then
    ElementWidget.icon_GreyElement:SetBrushFromTexture(Texture)
  end
  if ElementWidget.icon_ElementActivation then
    ElementWidget.icon_ElementActivation:SetBrushFromTexture(Texture)
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:ApplyEntryActiveState(Widget, bActive)
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Hidden = UE.ESlateVisibility.Collapsed
  local ActiveVisibility = Hidden
  local InactiveVisibility = Visible
  local TitleColor = InactiveTitleColor
  if bActive then
    ActiveVisibility = Visible
    InactiveVisibility = Hidden
    TitleColor = ActiveTitleColor
  end
  self:SetEntryWidgetVisibility(Widget, "Image_NotActivation", InactiveVisibility)
  self:SetEntryWidgetVisibility(Widget, "Image_Activation", ActiveVisibility)
  self:SetEntryWidgetVisibility(Widget, "Img_Active", ActiveVisibility)
  self:SetEntryWidgetVisibility(Widget, "Image_Normal", ActiveVisibility)
  self:SetEntryWidgetVisibility(Widget, "Image_Grey", InactiveVisibility)
  self:SetEntryWidgetVisibility(Widget, "SB_Content", ActiveVisibility)
  self:SetEntryWidgetVisibility(Widget, "SB_GreyContent", InactiveVisibility)
  if Widget.TextBlock_Title then
    local LinearColor = _SP.UIUtil.HexToFLinearColor(TitleColor)
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = LinearColor
    Widget.TextBlock_Title:SetColorAndOpacity(SlateColor)
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:SetEntryWidgetVisibility(Widget, WidgetName, Visibility)
  local Child = Widget and Widget[WidgetName]
  if Child and Child.SetVisibility then
    Child:SetVisibility(Visibility)
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:EntryHasAnnotation(Index)
  local Info = self.ElementList and self.ElementList[Index]
  if nil == Info then
    return false
  end
  local AbnormalInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ElementAbnormalUI, Info.Priority)
  return nil ~= AbnormalInfo and nil ~= AbnormalInfo.Annotation
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnEntryIconLoaded(Texture, Index)
  if nil == Texture then
    return
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.Element_Entry
  local Widget = ListWidget and ListWidget:GetEntryWidgetFromItem(Index - 1)
  if Widget and Widget.Image_ElementIcon then
    Widget.Image_ElementIcon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_BattleTutorialInfo_ElementAbnormal:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if nil == UIInputEvent or nil == _SP.DataManager or nil == _SP.DataManager.DataEnumTypeConfig then
    return false
  end
  if UIInputEvent.InputLogicKey ~= _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
    return false
  end
  if true == bIsTrigger then
    self:OnElementEntryClicked(nil, self.SelectedEntryIndex)
  end
  return true
end

return c_UMG_BattleTutorialInfo_ElementAbnormal
