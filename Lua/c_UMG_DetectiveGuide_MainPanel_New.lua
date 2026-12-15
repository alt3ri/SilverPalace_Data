local c_UMG_DetectiveGuide_MainPanel_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuide_MainPanel_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = ""
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_System_Text = ""
  self.WidgetHandleMap = {}
  self.ImageHandleList = {}
  self.WidgetBPHandleList = {}
  self.DailyActivityModule = self:GetOtherSubModule("DetectiveGuideDailyActivity")
  self.DetectiveGuideSystem = self:GetSubModuleSystem("DetectiveGuide")
  self.DetectiveGuideSystem:Bind_Delegate_OnSelectSystemFunctionType(self, self.OnSelectSystemFunctionType)
  self.DetectiveGuideSystem:Bind_Delegate_InitDataFinish(self, self.OnInitDataFinish)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1010100005)
end

function c_UMG_DetectiveGuide_MainPanel_New:OnUnInitialize()
  self.DetectiveGuideSystem:UnBind_Delegate_OnSelectSystemFunctionType()
  self.DetectiveGuideSystem:UnBind_Delegate_InitDataFinish()
  for index, Handle in pairs(self.WidgetBPHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPHandleList = {}
  for _, Handle in pairs(self.ImageHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.ImageHandleList = {}
  for _, HandleList in pairs(self.WidgetHandleMap) do
    for _, Handle in pairs(HandleList) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  self.WidgetHandleMap = {}
end

function c_UMG_DetectiveGuide_MainPanel_New:OnShow()
  self:AddTabList()
  if self.WidgetBP.UMG_MainMenu_Bg then
    self:StopUserWidgetAnimation(self.WidgetBP.UMG_MainMenu_Bg, "Common_In")
    local args = {
      WidgetBP = self.WidgetBP.UMG_MainMenu_Bg,
      AnimationName = self.DetectiveGuideSystem:GetBgCommonInAnimationName()
    }
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_DetectiveGuide_MainPanel_New:OnHide_ControllerBase()
  local btoHide = self.bIsShow == true
  if btoHide then
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID, self.bExitFromKey)
    self:OnHidden()
    self:PlayCommonStateAnimation("Common_Out")
    self:StopUserWidgetAnimation(self.WidgetBP.UMG_MainMenu_Bg, "Common_Out")
    local args = {
      WidgetBP = self.WidgetBP.UMG_MainMenu_Bg,
      AnimationName = "DetectiveGuide_Out"
    }
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_DetectiveGuide_MainPanel_New:OnHidden()
  self:RemoveTabList()
  if self.WidgetBP.UMG_MainMenu_Bg then
    self:StopUserWidgetAnimation(self.WidgetBP.UMG_MainMenu_Bg, self.DetectiveGuideSystem:GetBgCommonInAnimationName())
  end
end

function c_UMG_DetectiveGuide_MainPanel_New:OnInitDataFinish()
  self.SystemFunctionTypeList = self.DetectiveGuideSystem:GetSystemFunctionTypeList()
end

function c_UMG_DetectiveGuide_MainPanel_New:OnSelectSystemFunctionType(SystemFunctionType)
  local index = self:GetIndexBySystemFunctionType(SystemFunctionType)
  if index < 0 then
    return
  end
  self:UpdateCurrencyList()
  local SystemConfig = self.DetectiveGuideSystem:GetSystemFunctionTypeConfig(SystemFunctionType)
  if SystemConfig then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", SystemConfig.TransID)
  end
  if self.TabController then
    self.TabController:SelectTabByIndex(index)
  end
end

function c_UMG_DetectiveGuide_MainPanel_New:GetIndexBySystemFunctionType(SystemFunctionType)
  for index, value in ipairs(self.SystemFunctionTypeList) do
    if value == SystemFunctionType then
      return index
    end
  end
  return -1
end

function c_UMG_DetectiveGuide_MainPanel_New:AddTabList()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not PlatformUIModule then
    return
  end
  local TabWidget
  TabWidget = self.WidgetBP.Tab_PC
  self.TabController = PlatformUIModule:GetWidgetController("GeneralToolbar", TabWidget)
  if not self.TabController then
    return
  end
  self.TabController:BindEventOnTabSelected(self, self.OnTabSelected)
  local TabIconList = {}
  local RedDotInfoList = {}
  for _, SystemFunctionType in pairs(self.SystemFunctionTypeList) do
    local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_DetectiveGuideUI_SystemTable, SystemFunctionType)
    TabIconList[#TabIconList + 1] = Config.TabIconPath
    local RedDotInfo = {}
    RedDotInfo.RedDotConfigType = Config.RedDotEnum
    RedDotInfoList[#RedDotInfoList + 1] = RedDotInfo
  end
  local index = self:GetIndexBySystemFunctionType(self.DetectiveGuideSystem:GetCurShownSystemFunctionType())
  self.TabController:SetTabIconList(TabIconList, index, RedDotInfoList)
end

function c_UMG_DetectiveGuide_MainPanel_New:RemoveTabList()
  if self.TabController then
    self.TabController:UnBindEventOnTabSelected()
    self.TabController:Release()
    self.TabController = nil
  end
end

function c_UMG_DetectiveGuide_MainPanel_New:OnTabSelected(TabIndex)
  local SystemFunctionType = self.SystemFunctionTypeList[TabIndex]
  self.DetectiveGuideSystem:SetCurShownSystemFunctionType(SystemFunctionType)
end

function c_UMG_DetectiveGuide_MainPanel_New:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local currentSystemFunctionType = self.DetectiveGuideSystem:GetCurShownSystemFunctionType()
  local isDailyActivityTab = currentSystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DailyActivity
  if not self.DailyActivityModule then
    self.DailyActivityModule = self:GetOtherSubModule("DetectiveGuideDailyActivity")
  end
  if isDailyActivityTab and self.DailyActivityModule then
    self.DailyActivityModule:TrackDailyMission("button", "3")
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_DetectiveGuide_MainPanel_New:UpdateCurrencyList()
  local CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  if not CurrencyController then
    return
  end
  local CurFeatureKey = self.DetectiveGuideSystem:GetCurFeatureKey()
  CurrencyController:SetFeatureKey(CurFeatureKey)
  local CurrencyInfoList = self.DetectiveGuideSystem:GetCurCurrencyListInfoList()
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_DetectiveGuide_MainPanel_New:AddContentToMainPanel(InWidget, ControllerID)
  if not InWidget then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuide_MainPanel_New:AddContentToMainPanel() InWidget is nil")
    return
  end
  self.WidgetBP.Slot_Content:ClearChildren()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Content, self.WidgetBP, self.ControllerID, InWidget, ControllerID)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
end

function c_UMG_DetectiveGuide_MainPanel_New:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self.bExitFromKey = true
    local currentSystemFunctionType = self.DetectiveGuideSystem:GetCurShownSystemFunctionType()
    local isDailyActivityTab = currentSystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DailyActivity
    if isDailyActivityTab then
      if not self.DailyActivityModule then
        self.DailyActivityModule = self:GetOtherSubModule("DetectiveGuideDailyActivity")
      end
      if self.DailyActivityModule then
        self.DailyActivityModule:TrackDailyMission("button", "4")
      end
    end
    self.ParentSubModule:TryExitSystem()
    return true
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
    self.TabController:PrevTab()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
    self.TabController:NextTab()
    return true
  end
end

return c_UMG_DetectiveGuide_MainPanel_New
