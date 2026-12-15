local c_UMG_GachaUI_DrawRecord_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local WEB_LOAD_PHASE = {
  IDLE = 0,
  WAIT_LOADING = 1,
  WAIT_COMPLETE = 2,
  DELAY = 3
}
local WEB_LOAD_PHASE_NAME = {
  [WEB_LOAD_PHASE.IDLE] = "IDLE",
  [WEB_LOAD_PHASE.WAIT_LOADING] = "WAIT_LOADING",
  [WEB_LOAD_PHASE.WAIT_COMPLETE] = "WAIT_COMPLETE",
  [WEB_LOAD_PHASE.DELAY] = "DELAY"
}

function c_UMG_GachaUI_DrawRecord_Popup:OnConstruct()
  self.LoadingOutDelaySeconds = 1.0
  self.LoadTimeoutSeconds = 20.0
  self.WebLoadPhase = WEB_LOAD_PHASE.IDLE
  self.WebLoadElapsed = 0
  self.WebLoadDelayElapsed = 0
  self.WebLoadTickHandle = nil
end

function c_UMG_GachaUI_DrawRecord_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_Left_Switcher_Title_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Popup_Top_Left_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Filter_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Filter_Menu_List_Bar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WebBrowser_GachaRecord_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GachaUISystem = self.ParentSubModule:GetGachaUISystem()
  if not self.GachaUISystem then
    _SP.Logger.LogError("c_UMG_GachaUI_DrawRecord_Popup:OnInitialize GachaUISystem is nil!")
    return
  end
  self.GachaModule = self.ParentSubModule:GetOtherSubModule("Gacha")
  if not self.GachaModule then
    _SP.Logger.LogError("c_UMG_GachaUI_DrawRecord_Popup:OnInitialize GachaModule is nil")
    return
  end
  self.WidgetBinding.UMG_Popup_Top_Left_Switcher_Title_ActiveWidgetIndex = 0
  self:SetWidgetLuaBindingLocalizedText("Text_Filter_Text", 1972000005)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Filter_WBPText", 1000001001)
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Common_Filter_Menu_List_Bar.List_Option.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.TabReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_Common_Filter_Menu_List_Bar.List_Option.BP_OnEntryReleased, self, self.OnTabEntryReleased)
  self.TabFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Filter_Menu_List_Bar.List_Option.BP_OnListInitFinished, self, self.OnTabEntryFinished)
  self.TabClickBind = {}
end

function c_UMG_GachaUI_DrawRecord_Popup:OnUnInitialize()
  self:_UnRegisterWebLoadTick()
  if self.TabReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle)
    self.TabReleasedHandle = nil
  end
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  if self.TabFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabFinishedHandle)
    self.TabFinishedHandle = nil
  end
  self.TabClickBind = nil
end

function c_UMG_GachaUI_DrawRecord_Popup:OnShow()
  if not self.GachaUISystem then
    return
  end
  if not self.WebLoadTickHandle then
    self.WebLoadTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnWebLoadTick)
  end
  local CurrentPoolID = self.GachaUISystem:GetCurrentPoolID()
  self:SwitchPoolID(CurrentPoolID)
  self.IsOpenCombox = false
  self:SwitchComboxStyle(self.IsOpenCombox)
end

function c_UMG_GachaUI_DrawRecord_Popup:OnHidden()
  self:_UnRegisterWebLoadTick()
  self:_ResetWebLoadFlow()
  self.ParentSubModule:CancelGachaRecordRequest()
  for k, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    self.TabClickBind[k] = nil
  end
  self.WidgetBinding.WebBrowser_GachaRecord_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_GachaUI_DrawRecord_Popup:BindEvent_UMG_Common_Sort_ButtonClickedEvent()
  self.IsOpenCombox = not self.IsOpenCombox
  self:SwitchComboxStyle(self.IsOpenCombox)
end

function c_UMG_GachaUI_DrawRecord_Popup:SwitchComboxStyle(IsOpenCombox)
  if IsOpenCombox then
    self.WidgetBP.UMG_Common_Sort:WBPSetActive(true)
    self.WidgetBinding.UMG_Common_Filter_Menu_List_Bar_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local PoolList = self.GachaUISystem:GetValidPoolList() or {}
    if type(PoolList) == "table" and #PoolList > 0 then
      local HasGachaTypeShare = {}
      self.PoolList = {}
      for i = 1, #PoolList do
        local PoolID = PoolList[i].PoolID
        local GachaTypeShare = self.GachaUISystem:GetGachaTypeShare(PoolID)
        if not HasGachaTypeShare[GachaTypeShare] then
          HasGachaTypeShare[GachaTypeShare] = true
          table.insert(self.PoolList, PoolList[i])
        end
      end
      self.WidgetBP.UMG_Common_Filter_Menu_List_Bar.List_Option:BP_SetListItems(#self.PoolList)
    end
  else
    self.WidgetBP.UMG_Common_Sort:WBPSetActive(false)
    self.WidgetBinding.UMG_Common_Filter_Menu_List_Bar_Visibility = UE.ESlateVisibility.Collapsed
    _SP.UIManager:SwitchFocus(self.WidgetBP.UMG_Common_Sort)
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:SwitchPoolID(PoolID)
  self.CurPoolID = PoolID
  self.GachaUISystem:TrackDataReport_Gacha_GachaHistory({
    gacha_id = self.CurPoolID,
    gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID)
  })
  self.ParentSubModule:CancelGachaRecordRequest()
  self:_ResetWebLoadFlow()
  self.ParentSubModule:RequestGachaRecordURL(self.CurPoolID, self, self.OnGachaRecordURLReady)
  local Name = self.GachaUISystem:GetName(self.CurPoolID)
  local NameText = ""
  if Name then
    NameText = _SP.MultiLanguageManager:GetLanguageTransData(Name)
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Left_TextBlock_Title_Text", self.ParentSubModule.SubModuleConfig.LocID.HistoryTitle, nil, NameText)
  local TypeDesc = self.GachaUISystem:GetTypeDesc(self.CurPoolID)
  if TypeDesc then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Sort_Txt_Option_Text", TypeDesc)
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:OnGachaRecordURLReady(URL)
  if _SP.SPUtil.IsNullOrEmpty(URL) then
    _SP.Logger.LogError("c_UMG_GachaUI_DrawRecord_Popup:OnGachaRecordURLReady URL is empty, skip LoadURL PoolID:%d", self.CurPoolID or 0)
    return
  end
  _SP.Logger.LogFormat("c_UMG_GachaUI_DrawRecord_Popup:OnGachaRecordURLReady URL:%s", URL)
  self:_StartWebLoadFlow(URL)
end

function c_UMG_GachaUI_DrawRecord_Popup:_StartWebLoadFlow(URL)
  _SP.Logger.LogFormat("[Gacha] DrawRecord_Popup:_StartWebLoadFlow PoolID:%s phase:%s->WAIT_LOADING, PlayAnimation Loading_In, URL:%s", tostring(self.CurPoolID), WEB_LOAD_PHASE_NAME[self.WebLoadPhase], tostring(URL))
  self.WidgetBP.WebBrowser_GachaRecord:LoadURL(URL)
  self.WebLoadPhase = WEB_LOAD_PHASE.WAIT_LOADING
  self.WebLoadElapsed = 0
  self.WebLoadDelayElapsed = 0
  self:_PlayWebLoadAnimation("Loading_In")
end

function c_UMG_GachaUI_DrawRecord_Popup:_ResetWebLoadFlow()
  if self.WebLoadPhase ~= WEB_LOAD_PHASE.IDLE then
    _SP.Logger.LogFormat("[Gacha] DrawRecord_Popup:_ResetWebLoadFlow phase:%s->IDLE elapsed:%.2f", WEB_LOAD_PHASE_NAME[self.WebLoadPhase], self.WebLoadElapsed)
  end
  self.WebLoadPhase = WEB_LOAD_PHASE.IDLE
  self.WebLoadElapsed = 0
  self.WebLoadDelayElapsed = 0
end

function c_UMG_GachaUI_DrawRecord_Popup:_UnRegisterWebLoadTick()
  if self.WebLoadTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.WebLoadTickHandle)
    self.WebLoadTickHandle = nil
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:_PlayWebLoadAnimation(AnimationName)
  local bPlaySuccess = self:PlayAnimation(AnimationName, 0, 1, 0, 1, false)
  _SP.Logger.LogFormat("[Gacha] DrawRecord_Popup:_PlayWebLoadAnimation >>> PlayAnimation:%s loops:1 result:%s <<<", tostring(AnimationName), tostring(bPlaySuccess))
  return true == bPlaySuccess
end

function c_UMG_GachaUI_DrawRecord_Popup:_InjectGamepadJS()
  local GachaRecordSystem = self.ParentSubModule:GetGachaRecordSystem()
  if not GachaRecordSystem then
    _SP.Logger.LogError("[Gacha] c_UMG_GachaUI_DrawRecord_Popup:_InjectGamepadJS GachaRecordSystem is nil")
    return
  end
  local GamepadInjectInfo = GachaRecordSystem:GetGamepadInjectInfo()
  local GamepadTypeJS = string.format("window.GAMEPAD_TYPE = '%s';", tostring(GamepadInjectInfo.GamepadType))
  local GamepadEnabledJS = string.format("window.GACHA_GAMEPAD_ENABLED = %s;", tostring(GamepadInjectInfo.bGamepadEnabled))
  self.WidgetBP.WebBrowser_GachaRecord:ExecuteJavascript(GamepadTypeJS)
  self.WidgetBP.WebBrowser_GachaRecord:ExecuteJavascript(GamepadEnabledJS)
  _SP.Logger.LogFormat("[Gacha] DrawRecord_Popup:_InjectGamepadJS %s %s", GamepadTypeJS, GamepadEnabledJS)
end

function c_UMG_GachaUI_DrawRecord_Popup:OnWebLoadTick(DeltaTime)
  if self.WebLoadPhase == WEB_LOAD_PHASE.IDLE then
    return
  end
  self.WebLoadElapsed = self.WebLoadElapsed + DeltaTime
  if self.WebLoadElapsed >= self.LoadTimeoutSeconds then
    _SP.Logger.LogWarn("[Gacha] DrawRecord_Popup:OnWebLoadTick TIMEOUT elapsed:%.2f phase:%s, PlayAnimation Loading_Out (no JS inject)", self.WebLoadElapsed, WEB_LOAD_PHASE_NAME[self.WebLoadPhase])
    self:_PlayWebLoadAnimation("Loading_Out")
    self:_ResetWebLoadFlow()
    return
  end
  local bLoaded = self.WidgetBP.WebBrowser_GachaRecord:IsLoaded()
  if self.WebLoadPhase == WEB_LOAD_PHASE.WAIT_LOADING then
    if not bLoaded then
      self.WebLoadPhase = WEB_LOAD_PHASE.WAIT_COMPLETE
      _SP.Logger.LogFormat("[Gacha] DrawRecord_Popup:OnWebLoadTick phase WAIT_LOADING->WAIT_COMPLETE (new navigation loading, IsLoaded=false) elapsed:%.2f", self.WebLoadElapsed)
    end
  elseif self.WebLoadPhase == WEB_LOAD_PHASE.WAIT_COMPLETE then
    if bLoaded then
      _SP.Logger.LogFormat("[Gacha] DrawRecord_Popup:OnWebLoadTick phase WAIT_COMPLETE->DELAY (IsLoaded=true) elapsed:%.2f, inject JS now", self.WebLoadElapsed)
      self:_InjectGamepadJS()
      self.WebLoadPhase = WEB_LOAD_PHASE.DELAY
      self.WebLoadDelayElapsed = 0
    end
  elseif self.WebLoadPhase == WEB_LOAD_PHASE.DELAY then
    self.WebLoadDelayElapsed = self.WebLoadDelayElapsed + DeltaTime
    if self.WebLoadDelayElapsed >= self.LoadingOutDelaySeconds then
      _SP.Logger.LogFormat("[Gacha] DrawRecord_Popup:OnWebLoadTick phase DELAY done (delay:%.2f >= %.2f), PlayAnimation Loading_Out", self.WebLoadDelayElapsed, self.LoadingOutDelaySeconds)
      self:_PlayWebLoadAnimation("Loading_Out")
      self:_ResetWebLoadFlow()
    end
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:OnTabEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRecord_Popup:OnTabEntryInitialized Widget is nil!")
    return
  end
  if not self.PoolList[Index] then
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRecord_Popup:OnTabEntryInitialized Index Error! Index: %s", Index)
    return
  end
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
  self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabClick, Index)
  local TypeDesc = self.GachaUISystem:GetTypeDesc(self.PoolList[Index].PoolID)
  if TypeDesc then
    Widget:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(TypeDesc))
  end
  Widget:WBPSetListEnd(Index == #self.PoolList)
  Widget:WBPSetState(0)
  Widget.UMG_Common_Hover:WBPSetActive(false)
  local GachaTypeShare = self.GachaUISystem:GetGachaTypeShare(self.PoolList[Index].PoolID)
  local CurGachaTypeShare = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID)
  if GachaTypeShare == CurGachaTypeShare then
    Widget.CheckBox_Single:WBPSetActive(true)
  else
    Widget.CheckBox_Single:WBPSetActive(false)
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:OnTabEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:OnTabClick(DelegateID, Index)
  if not self.PoolList[Index] then
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRecord_Popup:OnTabClick Index Error! Index: %s", Index)
    return
  end
  if self.PoolList[Index].PoolID ~= self.CurPoolID then
    self:SwitchPoolID(self.PoolList[Index].PoolID)
    self.IsOpenCombox = false
    self:SwitchComboxStyle(self.IsOpenCombox)
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:OnTabEntryFinished()
  for i = 1, #self.PoolList do
    local Widget = self.WidgetBP.UMG_Common_Filter_Menu_List_Bar.List_Option:GetEntryWidgetFromItem(i - 1)
    if Widget then
      local GachaTypeShare = self.GachaUISystem:GetGachaTypeShare(self.PoolList[i].PoolID)
      local CurGachaTypeShare = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID)
      if GachaTypeShare == CurGachaTypeShare then
        _SP.UIManager:SwitchFocus(Widget)
        break
      end
    end
  end
end

function c_UMG_GachaUI_DrawRecord_Popup:ExitUI()
  self.ParentSubModule:CancelGachaRecordRequest()
  self:_ResetWebLoadFlow()
  self.WidgetBP.WebBrowser_GachaRecord:LoadURL("about:blank")
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_GachaUI_DrawRecord_Popup:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self:ExitUI()
end

function c_UMG_GachaUI_DrawRecord_Popup:BindEvent_Btn_CloseRecordMask_OnClicked()
  self:ExitUI()
end

function c_UMG_GachaUI_DrawRecord_Popup:BindEvent_UMG_Popup_Top_Left_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:ExitUI()
end

function c_UMG_GachaUI_DrawRecord_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self.bExitFromKey = true
    self:ExitUI()
    return true
  end
  return false
end

return c_UMG_GachaUI_DrawRecord_Popup
