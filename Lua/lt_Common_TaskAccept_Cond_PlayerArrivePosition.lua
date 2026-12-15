local lt_Common_TaskAccept_Cond_PlayerArrivePosition = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskAcceptSystem/AcceptCond/lt_Common_TaskAccept_Cond_Base")

function lt_Common_TaskAccept_Cond_PlayerArrivePosition:OnInitialize_CallFromBase(ParamsMap)
  if nil ~= ParamsMap and 4 == #ParamsMap then
    self.TargetDistance = tonumber(ParamsMap[1])
    self.TargetPosition = _SP.BaseType.FVector:new(tonumber(ParamsMap[2]), tonumber(ParamsMap[3]), tonumber(ParamsMap[4]))
  else
    _SP.Logger.LogError("lt_Common_TaskAccept_Cond_PlayerArrivePosition Param Error")
    return
  end
  self.TickFastDistance = self.TargetDistance + 1000
  self.TickPassTime = 0
  self.TickMaxTime = 0
  self.bNeedTickLC = true
end

function lt_Common_TaskAccept_Cond_PlayerArrivePosition:OnUnInitialize_CallFromBase()
end

function lt_Common_TaskAccept_Cond_PlayerArrivePosition:OnCoreTick(DeltaTime)
  self.TickPassTime = self.TickPassTime + DeltaTime
  if self.TickPassTime < self.TickMaxTime then
    return
  end
  self.TickPassTime = 0
  local CurrentState = _SP.WorldStateSystem:GetCurrentWorldState()
  if CurrentState ~= UE.EWorldState.EWS_PostFight and CurrentState ~= UE.EWorldState.EWS_Fight and CurrentState ~= UE.EWorldState.EWS_PreFight then
    local distance = UE.USPGameLuaFunctionLibrary.GetDistanceLocationToPlayer_CPP(self.TargetPosition.x, self.TargetPosition.y, self.TargetPosition.z)
    if distance <= self.TargetDistance then
      self:OnConditionEnd_Base()
    elseif distance < self.TickFastDistance then
      self.TickMaxTime = 0
    else
      self.TickMaxTime = 1
    end
  end
end

return lt_Common_TaskAccept_Cond_PlayerArrivePosition
