local s_CSM_IP_MobileDisplayScheduler = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IP_MobileDisplayScheduler:OnConstruct()
  self.PendingPreciousRequests = {}
  self.PendingNormalRequests = {}
  self.CurrentNormalBatch = nil
  self.State = self.ParentSubModule.SubModuleConfig.MobileDisplayState.Idle
  self._PreciousFinishedBindID = nil
  self._NormalFinishedBindID = nil
end

function s_CSM_IP_MobileDisplayScheduler:OnInitialize()
  self._PreciousItemGetSystem = self:GetSubModuleOtherSystem("PreciousItemGet")
  self._NormalItemGetSystem = self:GetSubModuleOtherSystem("NormalItemGet")
  self:_RegisterFinishedDelegates()
end

function s_CSM_IP_MobileDisplayScheduler:OnUnInitialize()
  self:_UnRegisterFinishedDelegates()
  self:_ResetScheduler()
  self._PreciousItemGetSystem = nil
  self._NormalItemGetSystem = nil
end

function s_CSM_IP_MobileDisplayScheduler:OnActive()
  self:_RegisterFinishedDelegates()
end

function s_CSM_IP_MobileDisplayScheduler:OnClear()
  self:_UnRegisterFinishedDelegates()
  self:_ResetScheduler()
end

function s_CSM_IP_MobileDisplayScheduler:OnCoreTick(DeltaTime)
  if self.State == self.ParentSubModule.SubModuleConfig.MobileDisplayState.Idle then
    self:_TryStartNextBatch()
  end
end

function s_CSM_IP_MobileDisplayScheduler:EnqueuePrecious(SideTipList)
  if not SideTipList then
    _SP.Logger.LogWarn("[MobileDisplayScheduler] EnqueuePrecious ignored nil request")
    return
  end
  local StateConfig = self.ParentSubModule.SubModuleConfig.MobileDisplayState
  if self.State == StateConfig.PlayingPrecious then
    self._PreciousItemGetSystem:PushNewSideTip(SideTipList)
    return
  end
  self.PendingPreciousRequests[#self.PendingPreciousRequests + 1] = SideTipList
end

function s_CSM_IP_MobileDisplayScheduler:ClearPendingPreciousRequests()
  self.PendingPreciousRequests = {}
end

function s_CSM_IP_MobileDisplayScheduler:EnqueueNormal(Request)
  if not (Request and Request.List) or not Request.ItemType then
    _SP.Logger.LogWarn("[MobileDisplayScheduler] EnqueueNormal ignored invalid request")
    return
  end
  self.PendingNormalRequests[#self.PendingNormalRequests + 1] = Request
end

function s_CSM_IP_MobileDisplayScheduler:_TryStartNextBatch()
  if #self.PendingPreciousRequests > 0 then
    self:_StartPreciousBatch()
  elseif #self.PendingNormalRequests > 0 then
    self:_StartNormalBatch()
  end
end

function s_CSM_IP_MobileDisplayScheduler:_StartPreciousBatch()
  local RequestList = self.PendingPreciousRequests
  self.PendingPreciousRequests = {}
  local SideTipList = {}
  for _, Request in ipairs(RequestList) do
    for _, TipInfo in pairs(Request) do
      SideTipList[#SideTipList + 1] = TipInfo
    end
  end
  self:_SetState(self.ParentSubModule.SubModuleConfig.MobileDisplayState.PlayingPrecious, "start precious")
  self._PreciousItemGetSystem:PushNewSideTip(SideTipList)
end

function s_CSM_IP_MobileDisplayScheduler:_StartNormalBatch()
  self.CurrentNormalBatch = self.PendingNormalRequests
  self.PendingNormalRequests = {}
  self:_SetState(self.ParentSubModule.SubModuleConfig.MobileDisplayState.PlayingNormal, "start normal")
  self._NormalItemGetSystem:PushNewBatch(self.CurrentNormalBatch)
end

function s_CSM_IP_MobileDisplayScheduler:_OnPreciousFinished()
  local StateConfig = self.ParentSubModule.SubModuleConfig.MobileDisplayState
  if self.State ~= StateConfig.PlayingPrecious then
    _SP.Logger.LogWarn("[MobileDisplayScheduler] Ignore Precious finished callback in state " .. tostring(self.State))
    return
  end
  self:_SetState(StateConfig.Idle, "precious finished")
end

function s_CSM_IP_MobileDisplayScheduler:_OnNormalFinished()
  local StateConfig = self.ParentSubModule.SubModuleConfig.MobileDisplayState
  if self.State ~= StateConfig.PlayingNormal then
    _SP.Logger.LogWarn("[MobileDisplayScheduler] Ignore Normal finished callback in state " .. tostring(self.State))
    return
  end
  self.CurrentNormalBatch = nil
  self:_SetState(StateConfig.Idle, "normal finished")
end

function s_CSM_IP_MobileDisplayScheduler:_SetState(NewState, Reason)
  if self.State == NewState then
    return
  end
  _SP.Logger.LogFormat("[MobileDisplayScheduler] State %s -> %s, reason=%s", tostring(self.State), tostring(NewState), tostring(Reason))
  self.State = NewState
end

function s_CSM_IP_MobileDisplayScheduler:_RegisterFinishedDelegates()
  if not self._PreciousItemGetSystem or not self._NormalItemGetSystem then
    _SP.Logger.LogError("[MobileDisplayScheduler] Display systems are not ready")
    return
  end
  if not self._PreciousFinishedBindID then
    self._PreciousFinishedBindID = self._PreciousItemGetSystem.OnAllTipsFinished:Register(self, self._OnPreciousFinished)
  end
  if not self._NormalFinishedBindID then
    self._NormalFinishedBindID = self._NormalItemGetSystem.OnAllTipsFinished:Register(self, self._OnNormalFinished)
  end
end

function s_CSM_IP_MobileDisplayScheduler:_UnRegisterFinishedDelegates()
  if self._PreciousFinishedBindID and self._PreciousItemGetSystem then
    self._PreciousItemGetSystem.OnAllTipsFinished:UnRegister(self._PreciousFinishedBindID)
    self._PreciousFinishedBindID = nil
  end
  if self._NormalFinishedBindID and self._NormalItemGetSystem then
    self._NormalItemGetSystem.OnAllTipsFinished:UnRegister(self._NormalFinishedBindID)
    self._NormalFinishedBindID = nil
  end
end

function s_CSM_IP_MobileDisplayScheduler:_ResetScheduler()
  self.PendingPreciousRequests = {}
  self.PendingNormalRequests = {}
  self.CurrentNormalBatch = nil
  self.State = self.ParentSubModule.SubModuleConfig.MobileDisplayState.Idle
end

return s_CSM_IP_MobileDisplayScheduler
