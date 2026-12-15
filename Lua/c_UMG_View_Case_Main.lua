local c_UMG_View_Case_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_View_Case_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PerformDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StaticText_6 = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local BindIDList = {}
  BindIDList[#BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayer_Panel.OnMarkPauseExecute, self, self.OnMarkPauseExecute)
  BindIDList[#BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayer_Panel.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  BindIDList[#BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayer_Panel.OnMovieStartPlay, self, self.OnMovieStartPlay)
  BindIDList[#BindIDList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayer_Panel.OnMoviePlayOver, self, self.OnMoviePlayOver)
  self.BindIDList = BindIDList
  self.isPlaying = true
  self.SkipDelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.SkipDelayTimer:Bind(self, self.OnTimeOut)
end

function c_UMG_View_Case_Main:OnUnInitialize()
  for _, BindID in ipairs(self.BindIDList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.BindIDList = {}
end

function c_UMG_View_Case_Main:OnShow()
  self.CaseUISys = self.ParentSubModule.SubSystems.CaseUI
  local CurrentCaseID = self.CaseUISys:GetCurrentCaseID()
  local CurrentPerformID = self.CaseUISys:GetCurrentPerformID()
  if CurrentPerformID then
    local CasePerformTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CasePerform)
    if CasePerformTable and CasePerformTable[CurrentPerformID] then
      local PerformData = CasePerformTable[CurrentPerformID]
      self:PlayMedia(PerformData)
    else
      _SP.Logger.LogCfgError("C_CasePerform", nil, nil, "c_UMG_View_Case_Main:OnShow - \230\156\170\230\137\190\229\136\176\229\137\167\230\131\133\233\133\141\231\189\174\239\188\140ID: %d", CurrentPerformID)
      self:PlayDefaultPerform(CurrentCaseID)
    end
  else
    self:PlayDefaultPerform(CurrentCaseID)
  end
  self:SetWidgetLuaBindingLocalizedText("StaticText_6", 1101200009)
  self.WidgetBP.Btn_Continue:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_View_Case_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    self:OnRemoveGamepadOperation()
  end
end

function c_UMG_View_Case_Main:OnEnterGamepadOperation()
end

function c_UMG_View_Case_Main:OnRemoveGamepadOperation()
end

function c_UMG_View_Case_Main:PlayMedia(PerformData)
  if PerformData then
    _SP.Logger.LogFormat("c_UMG_View_Case_Main:PlayDefaultPerform - \230\146\173\230\148\190\233\187\152\232\174\164\229\137\167\230\131\133\239\188\140\232\183\175\229\190\132: %s", PerformData.Path)
    self.WidgetBP.MoviePlayer_Panel:OpenSourceByPath(_SP.PathUtil.GetMoviePath(PerformData.Path), true)
    self.WidgetBP.MoviePlayer_Panel:SetLooping(false)
    self.WidgetBP.CP_CloseTip:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("PerformDesc", PerformData.NameID)
    self:StartSkipTimer(PerformData)
  end
end

function c_UMG_View_Case_Main:OnCoreTick(DeltaTime)
  if self.SkipDelayTimer:IsStart() then
    self.SkipDelayTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_View_Case_Main:StartSkipTimer(PerformData)
  if PerformData.SkipDelay and PerformData.SkipDelay > 0 then
    self.SkipDelayTimer:Start(false, PerformData.SkipDelay)
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    self.WidgetBP.Panel_Skip:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self:OnTimeOut()
  end
end

function c_UMG_View_Case_Main:OnTimeOut()
  self.SkipDelayTimer:Reset()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.WidgetBP.Panel_Skip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_View_Case_Main:PlayDefaultPerform(CurrentCaseID)
  local PerformData = self.CaseUISys:GetCaseOpenPerform(CurrentCaseID)
  if PerformData then
    self:PlayMedia(PerformData)
  end
end

function c_UMG_View_Case_Main:OnHidden()
  if self.CaseUISys then
    self.CaseUISys:ClearCurrentPerformID()
  end
  if self.ParentSubModule and self.ParentSubModule.Delegate_ToUIopState then
    _SP.Logger.LogFormat("c_UMG_View_Case_Main:OnHidden - \229\136\135\230\141\162\229\136\176UI\230\147\141\228\189\156\230\168\161\229\188\143")
    self.ParentSubModule.Delegate_ToUIopState:Broadcast()
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
end

function c_UMG_View_Case_Main:OnMarkPauseExecute()
end

function c_UMG_View_Case_Main:OnMovieLoadFinish()
  self.WidgetBP.MoviePlayer_Panel:Play()
end

function c_UMG_View_Case_Main:OnMovieStartPlay()
  self.isPlaying = true
end

function c_UMG_View_Case_Main:OnMoviePlayOver()
  self.isPlaying = false
  self:ShowStaticText()
end

function c_UMG_View_Case_Main:Btn_Continue_OnClicked()
  self:Btn_Skip_OnClicked()
end

function c_UMG_View_Case_Main:Btn_Skip_OnClicked()
  self.WidgetBP.MoviePlayer_Panel:Close()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_View_Case_Main:ShowStaticText()
  self.WidgetBP.CP_CloseTip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Continue_In)
  self.WidgetBP.Btn_Continue:SetVisibility(UE.ESlateVisibility.Visible)
end

function c_UMG_View_Case_Main:OnExitKeyExecute()
  self:Btn_Continue_OnClicked()
  return true
end

function c_UMG_View_Case_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    self:Btn_Skip_OnClicked()
    return true
  end
  return false
end

return c_UMG_View_Case_Main
