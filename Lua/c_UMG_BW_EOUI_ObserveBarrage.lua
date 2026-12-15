local c_UMG_BW_EOUI_ObserveBarrage = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_EOUI_ObserveBarrage:OnInitialize()
  self.MainSystem = self:GetSubModuleSystem("Main")
  self.OnCoreTickHandle = self.MainSystem.OnCoreTickMultiDelegate:Register(self, self.OnCoreTick)
  self.ExposeModule = self:GetOtherSubModule("ExposeModule")
  self.BarragePosMap = self.ExposeModule.SubModuleConfig.BarragePosMap
  self.TimeToTurnRead = self.WidgetBP.TimeToTurnRead or 0.25
  self.Timer_TurnRedMap = {}
  self.TimeToUpdateProgress = self.WidgetBP.TimeToUpdateProgress or 0.25
  self.Timer_UpdateProgressMap = {}
  self:CreateTimer()
  self.bIsLastTurn = false
  self.bCoreTick = false
  self.Timer_ShowNextBarrage = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimeToShowNextBarrage = self.WidgetBP.TimeToShowNextBarrage or 0.75
  self.Timer_ShowNextBarrage:Bind(self, self.OnShowNextBarrage)
  self.CurBarrageIndex = 1
  self.BarrageInfoList = {}
end

function c_UMG_BW_EOUI_ObserveBarrage:OnUnInitialize()
  self.MainSystem.OnCoreTickMultiDelegate:UnRegister(self.OnCoreTickHandle)
end

function c_UMG_BW_EOUI_ObserveBarrage:OnShow()
end

function c_UMG_BW_EOUI_ObserveBarrage:OnHidden()
end

function c_UMG_BW_EOUI_ObserveBarrage:OnCoreTick(DeltaTime)
  if not self.bCoreTick then
    return
  end
  for _, Timer in pairs(self.Timer_TurnRedMap) do
    Timer:TickEvent(DeltaTime)
  end
  for _, Timer in pairs(self.Timer_UpdateProgressMap) do
    Timer:TickEvent(DeltaTime)
  end
  self.Timer_ShowNextBarrage:TickEvent(DeltaTime)
end

function c_UMG_BW_EOUI_ObserveBarrage:ShowBarrageInfoList(BarrageInfoList, bIsLastTurn)
  self.BarrageInfoList = BarrageInfoList
  self.bIsLastTurn = bIsLastTurn
  self:ShowBarrageByIndex(1)
  self.Timer_ShowNextBarrage:Reset()
  self.Timer_ShowNextBarrage:Start(true, self.TimeToShowNextBarrage)
end

function c_UMG_BW_EOUI_ObserveBarrage:StartObserve()
  self:ResetView()
  self.bCoreTick = true
end

function c_UMG_BW_EOUI_ObserveBarrage:EndObserve()
  self.bCoreTick = false
  self:ResetTimer()
  self:PlayFadeOutAnimation()
end

function c_UMG_BW_EOUI_ObserveBarrage:Close()
  self:ResetView()
end

function c_UMG_BW_EOUI_ObserveBarrage:ShowBarrageByIndex(BarrageIndex)
  local BarrageInfo = self.BarrageInfoList[BarrageIndex]
  local Widget = self:GetWidgetByBarrageIndex(BarrageIndex)
  if not BarrageInfo or not Widget then
    return
  end
  self.CurBarrageIndex = BarrageIndex
  local DescID = BarrageInfo.BarrageCfg.BarrageContent
  local UIType = BarrageInfo.BarrageCfg.UIType
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.ShowText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(DescID))
  Widget:StopAllAnimations()
  local U_Offset = math.random(-100, 100) / 1000
  local V_Offset = math.random(-100, 100) / 1000
  if 1 == UIType then
    if Widget.Clue_Red then
      Widget.Clue_Red:GetDynamicMaterial():SetScalarParameterValue("Dissolve_U_Offset", U_Offset)
      Widget.Clue_Red:GetDynamicMaterial():SetScalarParameterValue("Dissolve_V_Offset", V_Offset)
    end
    Widget:PlayAnimation(Widget.Strip_Red)
  elseif self.MainSystem:IsProgressReachMax() then
    Widget:PlayAnimation(Widget.FadeIn)
  else
    if Widget.Clue_Black then
      Widget.Clue_Black:GetDynamicMaterial():SetScalarParameterValue("Dissolve_U_Offset", U_Offset)
      Widget.Clue_Black:GetDynamicMaterial():SetScalarParameterValue("Dissolve_V_Offset", V_Offset)
    end
    Widget:PlayAnimation(Widget.Strip_Admission)
  end
  local Timer_UpdateProgress = self.Timer_UpdateProgressMap[BarrageIndex]
  if Timer_UpdateProgress then
    Timer_UpdateProgress:Reset()
    Timer_UpdateProgress:Start(false, self.TimeToUpdateProgress)
  end
end

function c_UMG_BW_EOUI_ObserveBarrage:OnShowNextBarrage()
  _SP.Logger.LogFormat("c_UMG_BW_EOUI_ObserveBarrage:OnShowNextBarrage %d", #self.BarrageInfoList)
  local BarrageIndex = self.CurBarrageIndex + 1
  if BarrageIndex <= #self.BarrageInfoList then
    self:ShowBarrageByIndex(BarrageIndex)
  elseif BarrageIndex > #self.BarrageInfoList then
    self.Timer_ShowNextBarrage:Reset()
    if not self.bIsLastTurn then
      self:ExitCurBarrageTurn()
    end
  end
end

function c_UMG_BW_EOUI_ObserveBarrage:OnBarrageTurnRed(BarrageIndex)
end

function c_UMG_BW_EOUI_ObserveBarrage:OnUpdateProgress(BarrageIndex)
  local BarrageInfo = self.BarrageInfoList[BarrageIndex]
  self.MainSystem:UpdateProgress(BarrageInfo.ProgressToAdd)
end

function c_UMG_BW_EOUI_ObserveBarrage:ExitCurBarrageTurn()
  for BarrageIndex, value in pairs(self.BarrageInfoList) do
    local Widget = self:GetWidgetByBarrageIndex(BarrageIndex)
    local args = {
      WidgetBP = Widget,
      AnimationName = "Strip_exit",
      bIsReusable = true
    }
    if 1 == BarrageIndex then
      args.LuaObject = self
      args.Callback = self.OnBarrageExitAnimationEnd
    end
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_BW_EOUI_ObserveBarrage:PlayFadeOutAnimation()
  for BarrageIndex, value in pairs(self.BarrageInfoList) do
    if BarrageIndex > self.CurBarrageIndex then
      break
    end
    local Widget = self:GetWidgetByBarrageIndex(BarrageIndex)
    Widget:StopAnimation(Widget.Strip_Red)
    Widget:StopAnimation(Widget.Strip_Admission)
    Widget:StopAnimation(Widget.FadeIn)
    if Widget:IsAnimationPlaying(Widget.Strip_exit) then
      return
    end
    local args = {
      WidgetBP = Widget,
      AnimationName = "Strip_exit",
      bIsReusable = true
    }
    self:PlayUserWidgetAnimation(args)
  end
end

function c_UMG_BW_EOUI_ObserveBarrage:OnBarrageExitAnimationEnd()
  if not self.bIsLastTurn then
    self.MainSystem:OnBarrageTurnEnd()
  end
end

function c_UMG_BW_EOUI_ObserveBarrage:GetWidgetByBarrageIndex(BarrageIndex)
  local BarrageInfo = self.BarrageInfoList[BarrageIndex]
  if not BarrageInfo then
    return nil
  end
  local Widget = self.WidgetBP[self.BarragePosMap[BarrageInfo.TurnSeatID]]
  if not Widget then
    _SP.Logger.LogError("c_UMG_BW_EOUI_ObserveBarrage:GetWidgetByBarrageIndex() - Can not find Widget %s", tostring(self.BarragePosMap[BarrageInfo.TurnSeatID]))
    return nil
  end
  return Widget
end

function c_UMG_BW_EOUI_ObserveBarrage:ResetView()
  if self.ExposeModule then
    local BarragePosMap = self.ExposeModule.SubModuleConfig.BarragePosMap
    for _, Pos in pairs(BarragePosMap) do
      local Widget = self.WidgetBP[Pos]
      if Widget then
        Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget:StopAllAnimations()
      end
    end
  end
end

function c_UMG_BW_EOUI_ObserveBarrage:ResetTimer()
  for _, Timer in pairs(self.Timer_TurnRedMap) do
    Timer:Reset()
  end
  for _, Timer in pairs(self.Timer_UpdateProgressMap) do
    Timer:Reset()
  end
  self.Timer_ShowNextBarrage:Reset()
end

function c_UMG_BW_EOUI_ObserveBarrage:CreateTimer()
  if self.ExposeModule then
    local BarragePosMap = self.BarragePosMap
    for i = 1, #BarragePosMap do
      local Timer_TurnRed = _SP.DeclarationUtil.LuaTimerEvent()
      Timer_TurnRed:Bind(self, self.OnBarrageTurnRed, i)
      self.Timer_TurnRedMap[i] = Timer_TurnRed
      local Timer_UpdateProgress = _SP.DeclarationUtil.LuaTimerEvent()
      Timer_UpdateProgress:Bind(self, self.OnUpdateProgress, i)
      self.Timer_UpdateProgressMap[i] = Timer_UpdateProgress
    end
  end
end

return c_UMG_BW_EOUI_ObserveBarrage
