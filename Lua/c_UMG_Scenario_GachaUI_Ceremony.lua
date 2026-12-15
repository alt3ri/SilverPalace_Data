local c_UMG_Scenario_GachaUI_Ceremony = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/DynamicControllerBase/c_UMG_Scenario_DynamicControllerBase")
local ScenarioTypeConfig = _SP.DataManager.DataEnumTypeConfig.ScenarioType
local OptCacheType = {Shoot = 1, Turn = 2}

function c_UMG_Scenario_GachaUI_Ceremony:OnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnInitialize self:%s", tostring(self))
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Ceremony_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Input_Prompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Prompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  local InputBindingInfo = {LogicKey = "LK_None"}
  _SP.UIManager:RegisterUIInputBinding(self.ControllerID, InputBindingInfo)
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnInitialize self.WidgetBP.DeltaYFactor %s", tostring(self.WidgetBP.DeltaYFactor))
  self.DeltaYFactor = tonumber(self.WidgetBP.DeltaYFactor) or 1
  self.DeltaYFactor = math.max(self.DeltaYFactor, 0.01)
  self.DeltaYFactor = math.min(self.DeltaYFactor, 10)
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnInitialize self.WidgetBP.DeltaYFactor_Gamepad %s", tostring(self.WidgetBP.DeltaYFactor_Gamepad))
  self.DeltaYFactor_Gamepad = tonumber(self.WidgetBP.DeltaYFactor_Gamepad) or 0.7
  self.DeltaYFactor_Gamepad = math.max(self.DeltaYFactor_Gamepad, 0.01)
  self.DeltaYFactor_Gamepad = math.min(self.DeltaYFactor_Gamepad, 0.99)
  self.OnDragDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnDrag, self, self.OnDragging)
  self.OnDragStartDeleID = _SP.DelegateEntry:RegisterCPPDelegate_DragSurface(self.WidgetBP.DragSurface.OnStartExecute, self, self.OnDragStart)
  self:SetWidgetLuaBindingLocalizedText("Input_Prompt_1_WBPText", 1000001021)
  self.IsOpen = false
  self.TurnCoolDownOnlyGamepad = false
end

function c_UMG_Scenario_GachaUI_Ceremony:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnUnInitialize self:%s", tostring(self))
  self:UnRegisterQTESkipEvent()
  self:ClearResource()
  if self.OnDragDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragDeleID)
    self.OnDragDeleID = nil
  end
  if self.OnDragStartDeleID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.OnDragStartDeleID)
    self.OnDragStartDeleID = nil
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnShow")
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Scenario_GachaUI_Ceremony:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnHidden")
  self:UnRegisterQTESkipEvent()
  self:ClearResource()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget(OpenData)
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget self:%s", tostring(self))
  if self.bIsShow then
    self.IsUpdate = true
  else
    self.IsUpdate = false
    self.OptCacheType = nil
    self:ClearResource()
  end
  if not self.OnQTESkipHandle then
    self.OnQTESkipHandle = self.ParentSubModule.SubSystems.ScenarioUISys:RegisterQTESkipEvent(self, self.OnQTESkip)
  end
  if self.WidgetBP then
    self.IsOpen = false
    self.ScenarioType = nil
    self.IsTimeInfinite = false
    self.ScenarioInstanceID = nil
    self.ScenarioInstanceNodeID = nil
    if OpenData and _SP.SPUtil.CountTableNum(OpenData) > 0 then
      local OpenDataScenarioType = OpenData.Player and type(OpenData.Player) == "table" and OpenData.Player.ScenarioType or nil
      local bScenarioTypeValid = self:IsScenarioTypeValid(OpenDataScenarioType)
      local ScenarioType = bScenarioTypeValid and OpenDataScenarioType or self:GetCurrentScenarioType()
      bScenarioTypeValid = self:IsScenarioTypeValid(ScenarioType)
      if not bScenarioTypeValid then
        _SP.Logger.LogError("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - ScenarioType is invalid! " .. "OpenData.Player.ScenarioType = " .. tostring(OpenDataScenarioType) .. ", CurrentScenarioType = " .. tostring(ScenarioType))
        self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
        return
      end
      self.ScenarioInstanceID, self.ScenarioInstanceNodeID = self.ParentSubModule.SubSystems.ScenarioUISys:GetCurrentScenarioInstanceIDAndNodeID()
      if not self.ScenarioInstanceID or not self.ScenarioInstanceNodeID then
        _SP.Logger.LogError("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - ScenarioInstanceID or ScenarioInstanceNodeID is nil! " .. "ScenarioInstanceID = " .. tostring(self.ScenarioInstanceID) .. ", ScenarioInstanceNodeID = " .. tostring(self.ScenarioInstanceNodeID))
        return
      end
      _SP.Logger.LogFormat("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - ScenarioInstanceID: %s, ScenarioInstanceNodeID: %s", tostring(self.ScenarioInstanceID), tostring(self.ScenarioInstanceNodeID))
      self.IsOpen = true
      self.ScenarioType = ScenarioType
      self.OpenData = OpenData
      self.NeedSendQTEEnd = false
      self:InitProtectTime(OpenData.ProtectTime)
      if self.ScenarioType ~= ScenarioTypeConfig.C then
        self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEStart()
        self.NeedSendQTEEnd = true
      end
      if OpenData.PlayAudioID and OpenData.PlayAudioID ~= "" then
        _SP.AudioUtil.PlayAudioAt2DSync(tonumber(OpenData.PlayAudioID))
      end
      self.ShootNodeID = nil
      self.TurnNodeID = nil
      self.TimeOutNodeID = nil
      self.TargetNodeID = nil
      if OpenData.ShootNodeID and "" ~= OpenData.ShootNodeID then
        self.ShootNodeID = tonumber(OpenData.ShootNodeID)
      else
        _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - ShootNodeID is invalid! OpenData.ShootNodeID = " .. tostring(OpenData.ShootNodeID))
      end
      if OpenData.TurnNodeID and "" ~= OpenData.TurnNodeID then
        self.TurnNodeID = tonumber(OpenData.TurnNodeID)
      else
        _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - TurnNodeID is invalid! OpenData.TurnNodeID = " .. tostring(OpenData.TurnNodeID))
      end
      if OpenData.TimeOutNodeID and "" ~= OpenData.TimeOutNodeID then
        self.TimeOutNodeID = tonumber(OpenData.TimeOutNodeID)
      else
        _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - TimeOutNodeID is invalid! OpenData.TimeOutNodeID = " .. tostring(OpenData.TimeOutNodeID))
      end
      local PrepareSeekNodeIDs = {}
      if self.ShootNodeID then
        table.insert(PrepareSeekNodeIDs, self.ShootNodeID)
      end
      if self.TurnNodeID then
        table.insert(PrepareSeekNodeIDs, self.TurnNodeID)
      end
      if #PrepareSeekNodeIDs > 0 then
        self.ParentSubModule.SubSystems.ScenarioUISys.OnQTEPrepareSeekNodeOpenedEvent:Broadcast(PrepareSeekNodeIDs)
      end
      if self.TimeOutNodeID then
        self.ParentSubModule.SubSystems.ScenarioUISys.OnQTETimeOutNodeOpenedEvent:Broadcast(self.TimeOutNodeID)
      end
      _SP.Logger.LogFormat("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - OpenData.OptCacheTime: %s", tostring(OpenData.OptCacheTime))
      if OpenData.OptCacheTime and "" ~= OpenData.OptCacheTime then
        self.OptCacheTime = tonumber(OpenData.OptCacheTime) or 1
      else
        self.OptCacheTime = 1
      end
      if self.IsUpdate and self.OptCacheType ~= nil then
        local OptType = self.OptCacheType
        self.OptCacheType = nil
        if OptType == OptCacheType.Shoot then
          self:OnCeremonyShoot(true)
          return
        elseif OptType == OptCacheType.Turn then
          self:OnCeremonyTurn(true)
          return
        else
          _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - OptCacheType is invalid! OptCacheType = " .. tostring(OptType))
        end
      end
      if self.CountDownHandle and self.ViewModel then
        self.ViewModel:ClearTimer(self.CountDownHandle)
      end
      if not OpenData.CountDown or "" == OpenData.CountDown or OpenData.CountDown == "0" then
        self.IsTimeInfinite = true
      else
        self:InitCountDown()
      end
      if self.ScenarioInstanceID == 10666 and (5 == self.ScenarioInstanceNodeID or 22 == self.ScenarioInstanceNodeID) then
        self:ProcessArrowAnim()
      else
        self:StopLogicAnim()
      end
    else
      _SP.Logger.LogError("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - OpenData is nil")
    end
  else
    _SP.Logger.LogError("c_UMG_Scenario_GachaUI_Ceremony:OnOpenScenarioWidget() - WidgetBP is nil")
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:CloseScenarioWidget()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:CloseScenarioWidget self:%s", tostring(self))
  self:UnRegisterQTESkipEvent()
  self:ClearResource()
end

function c_UMG_Scenario_GachaUI_Ceremony:OnQTESkip()
  _SP.Logger.Log("[SM_Common_Scenario] c_UMG_Scenario_GachaUI_Ceremony:OnQTESkip - Close ceremony UI")
  self.ParentSubModule.SubSystems.ScenarioSys.DynamicUIManager:CloseDynamicWidget(self.ControllerID)
end

function c_UMG_Scenario_GachaUI_Ceremony:UnRegisterQTESkipEvent()
  if self.OnQTESkipHandle then
    self.ParentSubModule.SubSystems.ScenarioUISys:UnRegisterQTESkipEvent(self.OnQTESkipHandle)
    self.OnQTESkipHandle = nil
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:StopLogicAnim()
  local bArrow_InIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, "Arrow_In")
  if bArrow_InIsPlaying then
    self.WidgetBP:StopAnimation(self.WidgetBP.Arrow_In)
  end
  local bIdle_Arrow_InIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, "Idle_Arrow_In")
  if bIdle_Arrow_InIsPlaying then
    self.WidgetBP:StopAnimation(self.WidgetBP.Idle_Arrow_In)
  end
  local bArrow_LoopIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, "Arrow_Loop")
  if bArrow_LoopIsPlaying then
    self.WidgetBP:StopAnimation(self.WidgetBP.Arrow_Loop)
  end
  if bArrow_InIsPlaying or bIdle_Arrow_InIsPlaying or bArrow_LoopIsPlaying then
    local Arrow_Out_Aim = "Arrow_Out"
    if not self.WidgetBP[Arrow_Out_Aim] then
      _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:StopLogicAnim() - Arrow_Out animation is not found in WidgetBP")
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP[Arrow_Out_Aim])
    end
  end
  if self.Arrow_In_AimTimerHandle then
    self.ViewModel:ClearTimer(self.Arrow_In_AimTimerHandle)
    self.Arrow_In_AimTimerHandle = nil
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:ProcessArrowAnim()
  local Arrow_In_Aim = "Arrow_In"
  if 5 == self.ScenarioInstanceNodeID then
    Arrow_In_Aim = "Idle_Arrow_In"
  end
  if not self.WidgetBP[Arrow_In_Aim] then
    _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:ProcessArrowAnim() - Arrow_In animation is not found in WidgetBP Arrow_In_Aim: %s", tostring(Arrow_In_Aim))
    return
  end
  local bIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, Arrow_In_Aim)
  if bIsPlaying then
    self.WidgetBP:StopAnimation(self.WidgetBP[Arrow_In_Aim])
    _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:ProcessArrowAnim() - Arrow_In animation is playing, stop it first Arrow_In_Aim: %s", tostring(Arrow_In_Aim))
  end
  local AnimEndTime = self.WidgetBP[Arrow_In_Aim]:GetEndTime()
  if self.Arrow_In_AimTimerHandle then
    self.ViewModel:ClearTimer(self.Arrow_In_AimTimerHandle)
    self.Arrow_In_AimTimerHandle = nil
  end
  self.Arrow_In_AimTimerHandle = self.ViewModel:StartTimer_Callback(AnimEndTime, self, self.OnArrow_In_Aim_End, {})
  self.WidgetBP:PlayAnimation(self.WidgetBP[Arrow_In_Aim])
end

function c_UMG_Scenario_GachaUI_Ceremony:OnArrow_In_Aim_End()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnArrow_In_Aim_End")
  if self.WidgetBP and self.WidgetBP:IsValid() then
    local Arrow_Loop_Aim = "Arrow_Loop"
    if not self.WidgetBP[Arrow_Loop_Aim] then
      _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:OnArrow_In_Aim_End() - Arrow_Loop animation is not found in WidgetBP")
      return
    end
    local bIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, Arrow_Loop_Aim)
    if bIsPlaying then
      self.WidgetBP:StopAnimation(self.WidgetBP[Arrow_Loop_Aim])
      _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:OnArrow_In_Aim_End() - Arrow_Loop animation is playing, stop it first")
    end
    self.WidgetBP:PlayAnimation(self.WidgetBP[Arrow_Loop_Aim], 0, 0)
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:ProcessGetAnim()
  local Get_Aim = "Get"
  if not self.WidgetBP[Get_Aim] then
    _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:ProcessGetAnim() - Get_Aim animation is not found in WidgetBP")
    return
  end
  local bIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, Get_Aim)
  if bIsPlaying then
    self.WidgetBP:StopAnimation(self.WidgetBP[Get_Aim])
    _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:ProcessGetAnim() - Get_Aim animation is playing, stop it first")
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP[Get_Aim])
end

function c_UMG_Scenario_GachaUI_Ceremony:IsScenarioTypeValid(ScenarioType)
  if ScenarioType == ScenarioTypeConfig.A or ScenarioType == ScenarioTypeConfig.B then
    return true
  end
  return false
end

function c_UMG_Scenario_GachaUI_Ceremony:InitCountDown()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:InitCountDown - self.OpenData.CountDown: %s", tostring(self.OpenData.CountDown))
  self.InputWindowTime = tonumber(self.OpenData.CountDown) or 10
  self.InputWindowTime = math.max(self.InputWindowTime, 0.01)
  self.CountDownHandle = self.ViewModel:StartTimer_Callback(self.InputWindowTime, self, self.TimeOutHandle, {})
  self.ClickTimeLast = os.time()
end

function c_UMG_Scenario_GachaUI_Ceremony:TimeOutHandle()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:TimeOutHandle")
  if not self.IsOpen then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:TimeOutHandle self.IsOpen is false")
    return
  end
  self.TargetNodeID = self.TimeOutNodeID
  self:OnQTEProcess()
end

function c_UMG_Scenario_GachaUI_Ceremony:OnQTEProcess()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnQTEProcess")
  if self.IsOpen then
    self.IsOpen = false
    self:CommonQTEEnd()
    self:ClearResource()
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:ClearResource()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:ClearResource")
  if self.CountDownHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
  if self.NeedSendQTEEnd then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:ClearResource self.ShootNodeID " .. tostring(self.ShootNodeID) .. " self.TurnNodeID " .. tostring(self.TurnNodeID) .. " self.TimeOutNodeID " .. tostring(self.TimeOutNodeID) .. " self.TargetNodeID " .. tostring(self.TargetNodeID))
    if self.ParentSubModule.SubSystems.ScenarioUISys.APlayerWaitPrefetch == true then
      _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:ClearResource - APlayerWaitPrefetch is true, skip QTEEnd")
    else
      self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.ShootNodeID)
    end
    self.NeedSendQTEEnd = false
  end
  if self.OptCacheTimeHandle then
    self.ViewModel:ClearTimer(self.OptCacheTimeHandle)
    self.OptCacheTimeHandle = nil
  end
  if self.ProtectTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.ProtectTimerHandle)
  end
  self.ProtectTimerHandle = nil
  self.IsOpen = false
  self.ShootNodeID = nil
  self.TurnNodeID = nil
  self.TimeOutNodeID = nil
  self.TargetNodeID = nil
  self.ProtectTime = 0
  self.CurrentStartTime = 0
end

function c_UMG_Scenario_GachaUI_Ceremony:InitProtectTime(ProtectTimeParam)
  local ProtectTime = 0
  if nil ~= ProtectTimeParam and "" ~= ProtectTimeParam then
    ProtectTime = tonumber(ProtectTimeParam) or 0
  end
  self.ProtectTime = math.max(ProtectTime, 0)
  self:StartProtectTimer()
end

function c_UMG_Scenario_GachaUI_Ceremony:StartProtectTimer()
  if self.ProtectTimerHandle and self.ViewModel then
    self.ViewModel:ClearTimer(self.ProtectTimerHandle)
  end
  self.ProtectTimerHandle = nil
  self.CurrentStartTime = 0
  if not self.ViewModel then
    _SP.Logger.LogWarn("c_UMG_Scenario_GachaUI_Ceremony:StartProtectTimer ViewModel is nil")
    return
  end
  if self.ProtectTime <= 0 then
    return
  end
  self.ProtectTimerHandle = self.ViewModel:StartTimer_Callback(self.ProtectTime, self, self.OnProtectTimerEnd, {})
end

function c_UMG_Scenario_GachaUI_Ceremony:OnProtectTimerEnd()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnProtectTimerEnd")
  self.CurrentStartTime = self.ProtectTime or 0
  self.ProtectTimerHandle = nil
end

function c_UMG_Scenario_GachaUI_Ceremony:GetRemainProtectTime()
  local ProtectTime = self.ProtectTime or 0
  local ElapsedTime
  if self.ProtectTimerHandle and self.ViewModel then
    ElapsedTime = self.ViewModel:GetElapsedTimeByTimerID(self.ProtectTimerHandle)
  end
  if nil == ElapsedTime then
    ElapsedTime = ProtectTime
  end
  self.CurrentStartTime = ElapsedTime
  local RemainProtectTime = ProtectTime - self.CurrentStartTime
  return math.max(RemainProtectTime, 0)
end

function c_UMG_Scenario_GachaUI_Ceremony:CommonQTEEnd()
  self:CallQTEEnd()
  if self.WidgetBP and self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:CommonQTEEnd")
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:CallQTEEnd()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:CallQTEEnd self.ShootNodeID " .. tostring(self.ShootNodeID) .. " self.TurnNodeID " .. tostring(self.TurnNodeID) .. " self.TimeOutNodeID " .. tostring(self.TimeOutNodeID) .. " self.TargetNodeID " .. tostring(self.TargetNodeID))
  if self.ParentSubModule.SubSystems.ScenarioUISys.APlayerWaitPrefetch == true then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:CallQTEEnd - APlayerWaitPrefetch is true, skip QTEEnd")
    self.NeedSendQTEEnd = false
    return
  end
  local Param = {}
  Param.RemainProtectTime = self:GetRemainProtectTime()
  if self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.A or self.ScenarioType == _SP.DataManager.DataEnumTypeConfig.ScenarioType.B then
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.TargetNodeID, Param)
    self.NeedSendQTEEnd = false
  else
    _SP.Logger.LogError("c_UMG_Scenario_GachaUI_Ceremony:CallQTEEnd - ScenarioType is invalid! self.ScenarioType = " .. tostring(self.ScenarioType))
    self.ParentSubModule.SubSystems.ScenarioUISys:OnQTEEnd(self.TargetNodeID, Param)
    self.NeedSendQTEEnd = false
    return
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:GetCurrentScenarioType()
  local ScenarioSys = self.ParentSubModule.SubSystems.ScenarioSys
  if not ScenarioSys then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:GetCurrentScenarioType - ScenarioSys is nil")
    return nil
  end
  if not ScenarioSys.OnlyPlayingPlayer then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:GetCurrentScenarioType - OnlyPlayingPlayer is nil")
    return nil
  end
  self.ScenarioInstanceID = ScenarioSys.OnlyPlayingPlayer.ScenarioInstanceID
  if not self.ScenarioInstanceID then
    _SP.Logger.LogError("c_UMG_Scenario_GachaUI_Ceremony:GetCurrentScenarioType - ScenarioInstanceID is nil")
    return nil
  end
  local NowScenarioType = ScenarioSys:GetScenarioType(self.ScenarioInstanceID)
  if not NowScenarioType or -1 == NowScenarioType then
    _SP.Logger.LogError("c_UMG_Scenario_GachaUI_Ceremony:GetCurrentScenarioType - ScenarioType is invalid! ScenarioInstanceID = " .. tostring(self.ScenarioInstanceID))
    return nil
  end
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:GetCurrentScenarioType - NowScenarioType is " .. tostring(NowScenarioType))
  return NowScenarioType
end

function c_UMG_Scenario_GachaUI_Ceremony:SetCacheOptCacheType(OptCacheType)
  self.OptCacheType = OptCacheType
  if self.OptCacheTimeHandle then
    self.ViewModel:ClearTimer(self.OptCacheTimeHandle)
    self.OptCacheTimeHandle = nil
  end
  self.OptCacheTimeHandle = self.ViewModel:StartTimer_Callback(self.OptCacheTime, self, self.OnOptCacheTime, {})
end

function c_UMG_Scenario_GachaUI_Ceremony:OnOptCacheTime()
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnOptCacheTime")
  self.OptCacheType = nil
end

function c_UMG_Scenario_GachaUI_Ceremony:CanConsumeInput()
  if self.IsTimeInfinite then
    return true
  else
    local ClickTimeDiff = os.time() - self.ClickTimeLast
    if ClickTimeDiff <= self.InputWindowTime then
      return true
    end
  end
  return false
end

function c_UMG_Scenario_GachaUI_Ceremony:OnCeremonyShoot(ForceConsumeInput)
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnCeremonyShoot")
  self:StopLogicAnim()
  if not self.IsOpen then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnCeremonyShoot self.IsOpen is false")
    return
  end
  if not ForceConsumeInput and not self:CanConsumeInput() then
    self:SetCacheOptCacheType(OptCacheType.Shoot)
    return
  end
  self.TargetNodeID = self.ShootNodeID
  self:OnQTEProcess()
  self:ProcessGetAnim()
end

function c_UMG_Scenario_GachaUI_Ceremony:OnCeremonyTurn(ForceConsumeInput)
  _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnCeremonyTurn")
  self:StopLogicAnim()
  if not self.IsOpen then
    _SP.Logger.Log("c_UMG_Scenario_GachaUI_Ceremony:OnCeremonyTurn self.IsOpen is false")
    return
  end
  if not ForceConsumeInput and not self:CanConsumeInput() then
    self:SetCacheOptCacheType(OptCacheType.Turn)
    return
  end
  self.TargetNodeID = self.TurnNodeID
  self:OnQTEProcess()
end

function c_UMG_Scenario_GachaUI_Ceremony:BindEvent_Btn_Ceremony_OnClicked()
  _SP.Logger.LogFormat("c_UMG_Scenario_GachaUI_Ceremony:BindEvent_Btn_Ceremony_OnClicked")
  self:OnCeremonyShoot()
end

function c_UMG_Scenario_GachaUI_Ceremony:Turn()
  _SP.Logger.LogFormat("c_UMG_Scenario_GachaUI_Ceremony:Turn")
  self:OnCeremonyTurn()
end

function c_UMG_Scenario_GachaUI_Ceremony:OnDragStart(DelegateID, OffsetX, OffsetY, DragReason)
  self._DeltaY = 0
  self._CanTurn = true
end

function c_UMG_Scenario_GachaUI_Ceremony:OnDragging(DelegateID, OffsetX, OffsetY, DragReason)
  if not self._CanTurn then
    return
  end
  self._DeltaY = self._DeltaY + OffsetY
  if self._DeltaY >= 0 then
    return
  end
  if math.abs(self._DeltaY) > math.abs(self.DeltaYFactor * 50) then
    self:Turn()
    self._CanTurn = false
  end
end

function c_UMG_Scenario_GachaUI_Ceremony:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if 2 == self.DeviceType and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
      _SP.Logger.LogFormat("c_UMG_Scenario_GachaUI_Ceremony:OnKeyHappened_UIManager InputLogicKey:%s MoveVec.X:%s MoveVec.Y:%s", UIInputEvent.InputLogicKey, UIInputEvent.AxisValue.X, UIInputEvent.AxisValue.Y)
      if not self.TurnCoolDownOnlyGamepad and UIInputEvent.AxisValue.Y >= self.DeltaYFactor_Gamepad then
        self:Turn()
        self.TurnCoolDownOnlyGamepad = true
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Space or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
      self:BindEvent_Btn_Ceremony_OnClicked()
      return true
    end
  elseif 2 == self.DeviceType and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis then
    self.TurnCoolDownOnlyGamepad = false
  end
  return false
end

function c_UMG_Scenario_GachaUI_Ceremony:OnInputDeviceChanged(DeviceType)
  self.DeviceType = DeviceType
  if 1 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Ceremony_Text", 1972000013)
    self:SetWidgetLuaBindingLocalizedText("Input_Prompt_WBPText", 1000001451)
    self:SetWidgetLuaBindingValue("Input_Prompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Txt_Tips_Text", 1972000014)
  elseif 2 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Ceremony_Text", 1972000016)
    self:SetWidgetLuaBindingLocalizedText("Input_Prompt_WBPText", 1000001008)
    self:SetWidgetLuaBindingValue("Input_Prompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Txt_Tips_Text", 1972000015)
  elseif 3 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Txt_Ceremony_Text", 1972000013)
    self:SetWidgetLuaBindingValue("Input_Prompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("Txt_Tips_Text", 1972000014)
  end
end

return c_UMG_Scenario_GachaUI_Ceremony
