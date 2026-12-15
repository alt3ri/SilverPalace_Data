local c_UMG_Socialization_MainFrame = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Socialization_MainFrame:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Primary_Moblie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbBg_CanvasPanel_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbBg_CanvasPanel_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerbFg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = nil
end

function c_UMG_Socialization_MainFrame:OnShow()
  self:BindIconLoader()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", self.ParentSubModule.SubModuleConfig.PrimaryTitleTextID)
  self:SetupTopTab()
end

function c_UMG_Socialization_MainFrame:OnHidden()
  self:PlayProfileFadeOutAnimation()
  self:ReleaseIconLoader()
end

function c_UMG_Socialization_MainFrame:OnUnInitialize()
end

function c_UMG_Socialization_MainFrame:GetPrimaryTabController()
  local TabWidget
  TabWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Tab_Primary_PC
  if not TabWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(TabWidget)
end

function c_UMG_Socialization_MainFrame:GetTabIndexByName(TabName)
  if type(TabName) ~= "string" then
    return nil
  end
  for Index, TabData in ipairs(self.ParentSubModule.SubModuleConfig.TabConfig or {}) do
    if TabData.Name == TabName then
      return Index
    end
  end
  return nil
end

function c_UMG_Socialization_MainFrame:SetupTopTab()
  local TabController = self:GetPrimaryTabController()
  if not TabController or not TabController.FormatView then
    _SP.Logger.LogWarn("[c_UMG_Socialization_MainFrame:SetupTopTab] Tab controller missing")
    return
  end
  local TabIconList = {}
  local TabRedDotInfoList = {}
  for Index, TabData in ipairs(self.ParentSubModule.SubModuleConfig.TabConfig or {}) do
    TabIconList[#TabIconList + 1] = TabData.IconPath
    if TabData.RedDotConfigType ~= nil then
      TabRedDotInfoList[Index] = {
        RedDotConfigType = TabData.RedDotConfigType
      }
    end
  end
  local SelectIndex = 1
  local PendingTabName = self.ParentSubModule:GetPendingTabName()
  if type(PendingTabName) == "string" and "" ~= PendingTabName then
    SelectIndex = self:GetTabIndexByName(PendingTabName) or 1
  else
    local CurrentTab = self.ParentSubModule.TabManager and self.ParentSubModule.TabManager:GetCurrentTab()
    if CurrentTab and CurrentTab.Name then
      SelectIndex = self:GetTabIndexByName(CurrentTab.Name) or 1
    else
      SelectIndex = self:GetTabIndexByName("FriendList") or 1
    end
  end
  TabController:FormatView({
    IconPathList = TabIconList,
    SelectIndex = SelectIndex,
    OnTabSelected = function(Index)
      self:OnTopTabSelected(Index)
    end,
    RedDotInfoList = TabRedDotInfoList
  })
end

function c_UMG_Socialization_MainFrame:OnTopTabSelected(TabIndex)
  local TabData = self.ParentSubModule.SubModuleConfig.TabConfig and self.ParentSubModule.SubModuleConfig.TabConfig[TabIndex]
  if not TabData or type(TabData.Name) ~= "string" then
    _SP.Logger.LogWarn(string.format("[c_UMG_Socialization_MainFrame:OnTopTabSelected] tab config missing index=%s", tostring(TabIndex)))
    return
  end
  local TabManager = self.ParentSubModule.TabManager
  if not TabManager then
    _SP.Logger.LogWarn("[c_UMG_Socialization_MainFrame:OnTopTabSelected] TabManager missing")
    return
  end
  if TabManager:IsCurrentTab(TabData.Name) then
    return
  end
  self:RevertCommonBg()
  if not TabManager:SwitchTab(TabData.Name) then
    _SP.Logger.LogWarn(string.format("[c_UMG_Socialization_MainFrame:OnTopTabSelected] SwitchTab failed name=%s", TabData.Name))
  end
end

function c_UMG_Socialization_MainFrame:RefreshTopTitle(TabData)
  if type(TabData) ~= "table" then
    return
  end
  if TabData.Title ~= nil then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", TabData.Title)
  end
end

function c_UMG_Socialization_MainFrame:RefreshTopTabUI(tab_current)
  if nil == tab_current then
    return
  end
  local TabName = tab_current.Name
  local TabIndex = self:GetTabIndexByName(TabName)
  local TabData = TabIndex and self.ParentSubModule.SubModuleConfig.TabConfig[TabIndex] or nil
  if nil == TabData and type(tab_current.CustomData) == "table" then
    TabData = tab_current.CustomData
    TabIndex = self:GetTabIndexByName(TabData.Name) or TabIndex
  end
  self:RefreshTopTitle(TabData)
  if nil == TabIndex then
    _SP.Logger.LogWarn(string.format("[c_UMG_Socialization_MainFrame:RefreshTopTabUI] tab index missing name=%s", tostring(TabName)))
    return
  end
end

function c_UMG_Socialization_MainFrame:BindIconLoader()
  if self.IconLoader ~= nil then
    self:ReleaseIconLoader()
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader("Socialization_MainFrame")
end

function c_UMG_Socialization_MainFrame:ReleaseIconLoader()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Socialization_MainFrame:LoadAssetIcon(AssetPath, IconWidgetBP)
  if type(AssetPath) == "string" and "" ~= AssetPath then
    self.IconLoader:LoadIcon(AssetPath, self, self.OnIconLoaded, IconWidgetBP)
  end
end

function c_UMG_Socialization_MainFrame:OnIconLoaded(Texture, IconWidget)
  if nil == Texture or nil == IconWidget then
    return
  end
  IconWidget:SetBrushFromTexture(Texture)
end

function c_UMG_Socialization_MainFrame:ShowTabUI()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_Moblie_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Socialization_MainFrame:HideTabUI()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Tab_Primary_Moblie_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Socialization_MainFrame:SetProfileBg(BgHUDIconPath)
  local WidgetBP = self.WidgetBP
  local PlayerbBg = nil ~= WidgetBP and WidgetBP.PlayerbBg or nil
  if nil == PlayerbBg then
    _SP.Logger.LogWarn("[c_UMG_Socialization_MainFrame:SetProfileBg] PlayerbBg missing")
    return
  end
  self:LoadAssetIcon(BgHUDIconPath, PlayerbBg.Img_Bg)
  self:SetWidgetLuaBindingValue("UMG_Common_BG_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("PlayerbBg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("PlayerbFg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("PlayerbBg_CanvasPanel_Mobile_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("PlayerbBg_CanvasPanel_PC_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:PlayProfileFadeInAnimation()
end

function c_UMG_Socialization_MainFrame:PlayProfileFadeInAnimation()
  local WidgetBP = self.WidgetBP
  if nil == WidgetBP then
    return
  end
  local PlayerbBg = WidgetBP.PlayerbBg
  if nil ~= PlayerbBg and nil ~= PlayerbBg.Fade_In then
    PlayerbBg:PlayAnimation(PlayerbBg.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  end
  local PlayerbFg = WidgetBP.PlayerbFg
  if nil ~= PlayerbFg and nil ~= PlayerbFg.Fade_In then
    PlayerbFg:PlayAnimation(PlayerbFg.Fade_In, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  end
end

function c_UMG_Socialization_MainFrame:PlayProfileFadeOutAnimation()
  local WidgetBP = self.WidgetBP
  if nil == WidgetBP then
    return
  end
  local PlayerbBg = WidgetBP.PlayerbBg
  if nil ~= PlayerbBg and nil ~= PlayerbBg.Fade_Out then
    PlayerbBg:PlayAnimation(PlayerbBg.Fade_Out, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  end
  local PlayerbFg = WidgetBP.PlayerbFg
  if nil ~= PlayerbFg and nil ~= PlayerbFg.Fade_Out then
    PlayerbFg:PlayAnimation(PlayerbFg.Fade_Out, 0, 1, UE.EUMGSequencePlayMode.Forward, 1.0)
  end
end

function c_UMG_Socialization_MainFrame:RevertCommonBg()
  self:SetWidgetLuaBindingValue("UMG_Common_BG_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("PlayerbBg_Visibility", UE.ESlateVisibility.Hidden)
  self:SetWidgetLuaBindingValue("PlayerbFg_Visibility", UE.ESlateVisibility.Hidden)
end

function c_UMG_Socialization_MainFrame:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.ParentSubModule and self.ParentSubModule.TryExitSystem then
    self.ParentSubModule:TryExitSystem()
  else
    _SP.Logger.LogWarn("[c_UMG_Socialization_MainFrame:CloseGroup] ParentSubModule.TryExitSystem missing")
  end
end

return c_UMG_Socialization_MainFrame
