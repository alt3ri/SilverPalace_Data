local SM_Common_CaseInspect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CaseInspect.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CaseInspect/SMC_Common_CaseInspect"):New()
SM_Common_CaseInspect.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_CaseInspect/SL_Common_CaseInspect"):New()

function SM_Common_CaseInspect:OnConstruct(MainModuleConfig)
  self.CaseInspectAlternateLightCppSystem = nil
  self.CaseInspectObjectLightCppSystem = nil
end

function SM_Common_CaseInspect:OnInitialize(MainModuleConfig)
  if _SP.GetSPGameSystem ~= nil and nil ~= UE.USPCaseInspectAlternateLightSystem and nil ~= UE.USPCaseInspectAlternateLightSystem.StaticClass then
    self.CaseInspectAlternateLightCppSystem = _SP.GetSPGameSystem(UE.USPCaseInspectAlternateLightSystem.StaticClass())
  end
  if nil == self.CaseInspectAlternateLightCppSystem then
    _SP.Logger.LogWarn("[CIS][ALS] Native bridge not found in GlobalCppSystemList")
  end
  if _SP.GetSPGameSystem ~= nil and nil ~= UE.USPCaseInspectObjectLightSystem and nil ~= UE.USPCaseInspectObjectLightSystem.StaticClass then
    self.CaseInspectObjectLightCppSystem = _SP.GetSPGameSystem(UE.USPCaseInspectObjectLightSystem.StaticClass())
  end
  if nil == self.CaseInspectObjectLightCppSystem then
    _SP.Logger.LogWarn("[CIS][OL] Native bridge not found in GlobalCppSystemList")
  end
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "CaseInspectModule")
end

function SM_Common_CaseInspect:OnUnInitialize()
  self.CaseInspectAlternateLightCppSystem = nil
  self.CaseInspectObjectLightCppSystem = nil
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_CaseInspect:GetCaseInspectAlternateLightCppSystem()
  if self.CaseInspectAlternateLightCppSystem == nil and nil ~= _SP.GetSPGameSystem and nil ~= UE.USPCaseInspectAlternateLightSystem and nil ~= UE.USPCaseInspectAlternateLightSystem.StaticClass then
    self.CaseInspectAlternateLightCppSystem = _SP.GetSPGameSystem(UE.USPCaseInspectAlternateLightSystem.StaticClass())
  end
  return self.CaseInspectAlternateLightCppSystem
end

function SM_Common_CaseInspect:GetCaseInspectObjectLightCppSystem()
  if self.CaseInspectObjectLightCppSystem == nil and nil ~= _SP.GetSPGameSystem and nil ~= UE.USPCaseInspectObjectLightSystem and nil ~= UE.USPCaseInspectObjectLightSystem.StaticClass then
    self.CaseInspectObjectLightCppSystem = _SP.GetSPGameSystem(UE.USPCaseInspectObjectLightSystem.StaticClass())
  end
  return self.CaseInspectObjectLightCppSystem
end

function SM_Common_CaseInspect:NeedAutoTickSystem()
  return true
end

function SM_Common_CaseInspect:IsCaseInspectInstanceLoaded(ID)
  return self.SubSystems.CaseInspectSystem:IsCaseInspectInstanceLoaded(ID)
end

function SM_Common_CaseInspect:LoadCaseInspectInstance(ID)
  self.SubSystems.CaseInspectSystem:LoadCaseInspectInstance(ID)
end

function SM_Common_CaseInspect:UnloadCaseInspectInstance(ID)
  self.SubSystems.CaseInspectSystem:UnloadCaseInspectInstance(ID)
end

function SM_Common_CaseInspect:StartCaseInspect(ID)
  if self.SubSystems.CaseInspectSystem.CurrentActiveCaseInspectInstance then
    _SP.Logger.LogError(string.format("SM_Common_CaseInspect:StartCaseInspect, already has an active CaseInspect instance, cannot start ID:%d", ID))
    return
  end
  self.SubSystems.CaseInspectSystem:RequestStartCaseInspect(ID)
end

function SM_Common_CaseInspect:BindCaseInspectEndEvent(luaobject, callback, ...)
  self.SubSystems.CaseInspectSystem.OnCaseInspectEnd:Bind(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnbindCaseInspectEndEvent()
  self.SubSystems.CaseInspectSystem.OnCaseInspectEnd:UnBind()
end

function SM_Common_CaseInspect:GetCurrentUIState()
  return self.SubSystems.CaseInspectSystem:GetCurrentUIState()
end

function SM_Common_CaseInspect:BindCaseInspectUIStateChange(luaobject, callback, ...)
  self.SubSystems.CaseInspectSystem.OnUIStateChange:Bind(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnBindCaseInspectUIStateChange()
  self.SubSystems.CaseInspectSystem.OnUIStateChange:UnBind()
end

function SM_Common_CaseInspect:BindCaseInspectClueChange(luaobject, callback, ...)
  self.SubSystems.CaseInspectSystem.OnClueDataChange:Bind(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnBindCaseInspectClueChange()
  self.SubSystems.CaseInspectSystem.OnClueDataChange:UnBind()
end

function SM_Common_CaseInspect:NotifyClueCollectAnimationFinished(ClueID)
  self.SubSystems.CaseInspectSystem:NotifyClueCollectAnimationFinished(ClueID)
end

function SM_Common_CaseInspect:GetCurrentCaseInspectCanExit()
  return self.SubSystems.CaseInspectSystem:GetCurrentCaseInspectCanExit()
end

function SM_Common_CaseInspect:IsCameraCanMove()
  return self.SubSystems.CaseInspectSystem:IsCameraCanMove()
end

function SM_Common_CaseInspect:IsCameraCanMoveByID(ID)
  return self.SubSystems.CaseInspectSystem:IsCameraCanMoveByID(ID)
end

function SM_Common_CaseInspect:TryExitCurCaseInspectScene()
  self.SubSystems.CaseInspectSystem:TryExitCurCaseInspectScene()
end

function SM_Common_CaseInspect:IsCrosshairCanInteract()
  return self.SubSystems.CaseInspectSystem:IsCrosshairCanInteract()
end

function SM_Common_CaseInspect:GetHoveredClueID()
  return self.SubSystems.CaseInspectSystem:GetHoveredClueID()
end

function SM_Common_CaseInspect:GetCurrentClueList()
  return self.SubSystems.CaseInspectSystem:GetCurrentClueList()
end

function SM_Common_CaseInspect:GetCurrentObjectList()
  return self.SubSystems.CaseInspectSystem:GetCurrentObjectList()
end

function SM_Common_CaseInspect:GetShownClueIDList()
  return self.SubSystems.CaseInspectSystem:GetShownClueIDList()
end

function SM_Common_CaseInspect:RegisterCaseInspectResultBroadcast(luaobject, callback, ...)
  return self.SubSystems.CaseInspectSystem.CaseInspectResultBroadcast:Register(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnregisterCaseInspectResultBroadcast(bindID)
  self.SubSystems.CaseInspectSystem.CaseInspectResultBroadcast:UnRegister(bindID)
end

function SM_Common_CaseInspect:BindOnClickEvent(luaobject, callback, ...)
  self.SubSystems.CaseInspectSystem.OnClickEvent:Bind(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnbindOnClickEvent()
  self.SubSystems.CaseInspectSystem.OnClickEvent:UnBind()
end

function SM_Common_CaseInspect:UpdateCursorPos(Pos)
  self.SubSystems.CaseInspectSystem:UpdateCursorPos(Pos)
end

function SM_Common_CaseInspect:TouchStart(Pos)
  self.SubSystems.CaseInspectSystem:TouchStart(Pos)
end

function SM_Common_CaseInspect:BindCaseInspectCountdownEnd(luaobject, callback, ...)
  self.SubSystems.CaseInspectSystem.OnCountdownEnd:Bind(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnBindCaseInspectCountdownEnd()
  self.SubSystems.CaseInspectSystem.OnCountdownEnd:UnBind()
end

function SM_Common_CaseInspect:AutomaticAcquireAllItemClues()
  self.SubSystems.CaseInspectSystem:AutomaticAcquireAllItemClues()
end

function SM_Common_CaseInspect:TryEnterEnjoymentMode()
  self.SubSystems.CaseInspectSystem:TryEnterEnjoymentMode()
end

function SM_Common_CaseInspect:TryExitEnjoymentMode()
  self.SubSystems.CaseInspectSystem:TryExitEnjoymentMode()
end

function SM_Common_CaseInspect:PauseGame()
  return self.SubSystems.CaseInspectSystem:PauseGame()
end

function SM_Common_CaseInspect:ResumeGame()
  return self.SubSystems.CaseInspectSystem:ResumeGame()
end

function SM_Common_CaseInspect:OnHoldMoveKey(Vect2D)
  return self.SubSystems.CaseInspectSystem:OnHoldMoveKey(Vect2D)
end

function SM_Common_CaseInspect:OnPressMoveKey(Vect2D)
  return self.SubSystems.CaseInspectSystem:OnPressMoveKey(Vect2D)
end

function SM_Common_CaseInspect:OnReleaseMoveKey(Vect2D)
  return self.SubSystems.CaseInspectSystem:OnReleaseMoveKey(Vect2D)
end

function SM_Common_CaseInspect:SetRotVect2D(Vect2D)
  return self.SubSystems.CaseInspectSystem:SetRotVect2D(Vect2D)
end

function SM_Common_CaseInspect:AccumulateRotVect2D(Vect2D)
  return self.SubSystems.CaseInspectSystem:AccumulateRotVect2D(Vect2D)
end

function SM_Common_CaseInspect:SetCameraWave(Vect2D)
  return self.SubSystems.CaseInspectSystem:SetCameraWave(Vect2D)
end

function SM_Common_CaseInspect:OnMouseLeftClick(itemID)
  return self.SubSystems.CaseInspectSystem:OnMouseLeftClick(itemID)
end

function SM_Common_CaseInspect:GetIsRotatable()
  return self.SubSystems.ItemMoveAndReboundSystem:GetIsRotatable()
end

function SM_Common_CaseInspect:UIStartComplete()
  self.SubSystems.CaseInspectSystem:UIStartComplete()
end

function SM_Common_CaseInspect:GetCameraMode()
  return self.SubSystems.CaseInspectCameraSystem:GetCameraMode()
end

function SM_Common_CaseInspect:IsInSpecificCaseInspect(ID)
  return self.SubSystems.CaseInspectSystem:IsInSpecificCaseInspect(ID)
end

function SM_Common_CaseInspect:EnableAlternateLightDebug()
  return self.SubSystems.CaseInspectSystem:SetAlternateLightDebugEnabled(true)
end

function SM_Common_CaseInspect:DisableAlternateLightDebug()
  return self.SubSystems.CaseInspectSystem:SetAlternateLightDebugEnabled(false)
end

function SM_Common_CaseInspect:OpenAlternateLight()
  _SP.Logger.Log("SM_Common_CaseInspect:open als")
  return self.SubSystems.AlternateLightSourceSystem:OpenALS()
end

function SM_Common_CaseInspect:CloseAlternateLight()
  _SP.Logger.Log("SM_Common_CaseInspect:close als")
  return self.SubSystems.AlternateLightSourceSystem:CloseALS()
end

function SM_Common_CaseInspect:SwitchAlternateLight()
  local Instance = self.SubSystems.CaseInspectSystem.CurrentActiveCaseInspectInstance
  if nil == Instance then
    return false
  end
  return self.SubSystems.AlternateLightSourceSystem:SwitchALS(Instance.CurrentLayer)
end

function SM_Common_CaseInspect:SwitchALS()
  return self:SwitchAlternateLight()
end

function SM_Common_CaseInspect:UpdateAlternateLightAimByScreenPosition(ScreenPosition)
  return self.SubSystems.AlternateLightSourceSystem:UpdateAimByScreenPosition(ScreenPosition)
end

function SM_Common_CaseInspect:IsAlternateLightClueRevealCompleted(ClueID)
  return self.SubSystems.AlternateLightSourceSystem:IsClueRevealCompleted(ClueID)
end

function SM_Common_CaseInspect:IsAlternateLightAvailable()
  return self.SubSystems.AlternateLightSourceSystem:IsAvailable()
end

function SM_Common_CaseInspect:RegisterAlternateLightOpenBroadcast(luaobject, callback, ...)
  return self.SubSystems.AlternateLightSourceSystem:RegisterLightOpenBroadcast(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnregisterAlternateLightOpenBroadcast(bindID)
  self.SubSystems.AlternateLightSourceSystem:UnregisterLightOpenBroadcast(bindID)
end

function SM_Common_CaseInspect:RegisterAlternateLightCloseBroadcast(luaobject, callback, ...)
  return self.SubSystems.AlternateLightSourceSystem:RegisterLightCloseBroadcast(luaobject, callback, ...)
end

function SM_Common_CaseInspect:UnregisterAlternateLightCloseBroadcast(bindID)
  self.SubSystems.AlternateLightSourceSystem:UnregisterLightCloseBroadcast(bindID)
end

function SM_Common_CaseInspect:IsAlternateLightEnabled()
  return self.SubSystems.CaseInspectSystem:IsAlternateLightEnabled() == true
end

function SM_Common_CaseInspect:StartCaseInspectForDebug(ID)
  _SP.Logger.LogWarn(string.format("SM_Common_CaseInspect:StartCaseInspectForDebug, ID=%d", ID))
  self:StartCaseInspect(ID)
end

function SM_Common_CaseInspect:GM_CI_LoadCaseInspectInstance(ID)
  _SP.Logger.Log(string.format("[CaseInspect]:GM load"))
  self:LoadCaseInspectInstance(ID)
end

function SM_Common_CaseInspect:GM_CI_StartCaseInspectInstance(ID)
  _SP.Logger.Log(string.format("[CaseInspect]:GM start"))
  self:StartCaseInspect(ID)
end

function SM_Common_CaseInspect:GM_CI_UnloadCaseInspectInstance(ID)
  _SP.Logger.Log(string.format("[CaseInspect]:GM unload"))
  self:UnloadCaseInspectInstance(ID)
end

return SM_Common_CaseInspect
