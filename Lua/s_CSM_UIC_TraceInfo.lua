local s_CSM_UIC_TraceInfo = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_TraceInfo:OnConstruct(waitingList)
  self.DelegateIDBase = 1
  self.CurActiveDelegateID = nil
  self.ControllerMap = {}
  self.ActiveDelegateIDStack = {}
  self.bShouldShowTraceInfo = false
  self.bCanOpenTraceInfo = false
  self.C_BattleFieldTargetTemplate = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldTargetTemplate)
  self.C_BattleFieldTargetUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldTargetUITable)
end

function s_CSM_UIC_TraceInfo:OnInitialize(waitingList)
  self.TraceInfo_Lua = self.ViewModel:GetWidgetLuaObject("UMG_HUDCommon_TraceInfo")
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HUD_TraceInfo,
    WidgetName = "UMG_HUDCommon_TraceInfo"
  })
  self:InitBattleTargetSystem()
end

function s_CSM_UIC_TraceInfo:OnUnInitialize()
  self:UnInitBattleTargetSystem()
  for DelegateID, Controller in pairs(self.ControllerMap) do
    Controller:OnDestruct()
  end
  self.ControllerMap = {}
end

function s_CSM_UIC_TraceInfo:OnActive()
end

function s_CSM_UIC_TraceInfo:OnClear(waitingList)
end

function s_CSM_UIC_TraceInfo:OnSystemFunctionActive(param)
  if self.bShouldShowTraceInfo then
    self.ViewModel:OpenWidget("UMG_HUDCommon_TraceInfo")
  end
  self.bCanOpenTraceInfo = true
  self.ProxyHandle:OnSystemFunctionActiveFinish()
end

function s_CSM_UIC_TraceInfo:OnSystemFunctionDeActive()
  self.ViewModel:CloseWidget("UMG_HUDCommon_TraceInfo")
  self.bCanOpenTraceInfo = false
  self.ProxyHandle:OnSystemFunctionDeActiveFinish()
end

function s_CSM_UIC_TraceInfo:GetTraceInfoController(Tag, ...)
  local DelegateID = self.DelegateIDBase
  self.DelegateIDBase = self.DelegateIDBase + 1
  local Controller = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/TraceInfo/lt_UIC_Controller_TraceInfo").New(self, DelegateID, Tag, ...)
  self.ControllerMap[DelegateID] = Controller
  return Controller
end

function s_CSM_UIC_TraceInfo:SetTextByDelegateID(DelegateID, ...)
  if not self:IsDelegateIDActive(DelegateID) then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  self.TraceInfo_Lua:SetTraceInfoText(...)
end

function s_CSM_UIC_TraceInfo:PlayAnimationByDelegateID(DelegateID, AnimationName, ...)
  if not self:IsDelegateIDActive(DelegateID) then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  self.TraceInfo_Lua:PlayAnimation(AnimationName, ...)
end

function s_CSM_UIC_TraceInfo:SetIconNameByDelegateID(DelegateID, IconName)
  if not self:IsDelegateIDActive(DelegateID) then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  self.TraceInfo_Lua:SetIconName(IconName)
end

function s_CSM_UIC_TraceInfo:ActiveControllerByDelegateID(DelegateID)
  if not DelegateID or self:IsDelegateIDActive(DelegateID) then
    return
  end
  local Controller = self.ControllerMap[DelegateID]
  if not Controller then
    return
  end
  _SP.Logger.Log("s_CSM_UIC_TraceInfo:ActiveController", Controller.Tag)
  self:RemoveDelegateIDFromStack(DelegateID)
  table.insert(self.ActiveDelegateIDStack, 1, DelegateID)
  self.CurActiveDelegateID = DelegateID
  self:SetTextByDelegateID(DelegateID, table.unpack(Controller.TextArgs))
  self:SetIconNameByDelegateID(DelegateID, Controller.IconName)
  self.bShouldShowTraceInfo = true
  if self.bCanOpenTraceInfo then
    self.ViewModel:OpenWidget("UMG_HUDCommon_TraceInfo")
  end
end

function s_CSM_UIC_TraceInfo:DeActivateControllerByDelegateID(DelegateID)
  self:RemoveDelegateIDFromStack(DelegateID)
  if self.CurActiveDelegateID == DelegateID then
    self.CurActiveDelegateID = nil
    self:ActiveControllerByDelegateID(self.ActiveDelegateIDStack[1])
  end
  if 0 == #self.ActiveDelegateIDStack then
    self.bShouldShowTraceInfo = false
    self.ViewModel:CloseWidget("UMG_HUDCommon_TraceInfo")
  end
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    _SP.Logger.Log("s_CSM_UIC_TraceInfo:DeActiveController", Controller.Tag)
  end
end

function s_CSM_UIC_TraceInfo:RemoveDelegateIDFromStack(DelegateID)
  local RemoveIndex
  for index, TempDelegateID in pairs(self.ActiveDelegateIDStack) do
    if TempDelegateID == DelegateID then
      RemoveIndex = index
      break
    end
  end
  if RemoveIndex then
    table.remove(self.ActiveDelegateIDStack, RemoveIndex)
  end
end

function s_CSM_UIC_TraceInfo:ReleaseControllerByDelegateID(DelegateID)
  local Controller = self.ControllerMap[DelegateID]
  if Controller then
    self:DeActivateControllerByDelegateID(DelegateID)
    Controller:OnDestruct()
    self.ControllerMap[DelegateID] = nil
  end
end

function s_CSM_UIC_TraceInfo:IsDelegateIDActive(DelegateID)
  if not DelegateID then
    return false
  end
  return self.CurActiveDelegateID == DelegateID
end

function s_CSM_UIC_TraceInfo:InitBattleTargetSystem()
  self.BattleTargetController = self:GetTraceInfoController("BattleTarget", "Fight")
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  self.BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
end

function s_CSM_UIC_TraceInfo:UnInitBattleTargetSystem()
  if self.BattleTargetController then
    self.BattleTargetController:Release()
    self.BattleTargetController = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
end

function s_CSM_UIC_TraceInfo:OnEnterWorldState(FromStateObj, ToStateObj)
  local FromWorldState = FromStateObj.EWS
  local ToWorldState = ToStateObj.EWS
  if ToWorldState == UE.EWorldState.EWS_Fight then
    local Ret = self:InitBattleTargetInfo()
    if not Ret then
      return
    end
    if self.BattleTargetController then
      self:UpdateBattleTargetText()
    end
  elseif FromWorldState == UE.EWorldState.EWS_Fight and self.BattleTargetController and self.TemplateText then
    self.TemplateText = nil
    self.TemplateType = nil
    self.Params = {}
    self.BattleTargetController:DeActivate()
  end
end

function s_CSM_UIC_TraceInfo:InitBattleTargetInfo()
  self.TemplateText = nil
  self.TemplateType = nil
  self.Params = {}
  if not self.BattleFieldModule or not self:CheckShowBattleTarget() then
    return false
  end
  local BattleFieldID = self.BattleFieldModule:GetCurrentBattleFieldID()
  local BattleFieldTargetConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFieldTargetUITable, BattleFieldID)
  if BattleFieldTargetConfig and BattleFieldTargetConfig.TemplateType == _SP.DataManager.DataEnumTypeConfig.EBattleFieldTargetTemplateType.None then
    return false
  elseif not BattleFieldTargetConfig then
    self.TemplateType = _SP.DataManager.DataEnumTypeConfig.EBattleFieldTargetTemplateType.KillCount
    self.TemplateText = 1010600051
    local BattleFieldTargetTemplateTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFieldTargetTemplate, self.TemplateType)
    if BattleFieldTargetTemplateTypeConfig and BattleFieldTargetTemplateTypeConfig.TemplateText then
      self.TemplateText = BattleFieldTargetTemplateTypeConfig.TemplateText
    end
    return true
  end
  local TemplateType = BattleFieldTargetConfig.TemplateType
  if not TemplateType then
    _SP.Logger.LogWarn("s_CSM_UIC_TraceInfo:InitBattleTargetInfo - TemplateType not found, BattleFieldID is %s", tostring(BattleFieldID))
    return false
  end
  local TemplateText
  local BattleFieldTargetTemplateTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BattleFieldTargetTemplate, TemplateType)
  if BattleFieldTargetTemplateTypeConfig and BattleFieldTargetTemplateTypeConfig.TemplateText then
    TemplateText = BattleFieldTargetTemplateTypeConfig.TemplateText
  end
  if BattleFieldTargetConfig.OverrideTemplateText then
    TemplateText = BattleFieldTargetConfig.OverrideTemplateText
  end
  self.TemplateText = TemplateText
  self.TemplateType = TemplateType
  self.Params = BattleFieldTargetConfig.Params or {}
  return self.TemplateText ~= nil
end

function s_CSM_UIC_TraceInfo:UpdateBattleTargetText()
  if not self.TemplateText or not self.BattleTargetController then
    return
  end
  local bIsValid = true
  if self.TemplateType == _SP.DataManager.DataEnumTypeConfig.EBattleFieldTargetTemplateType.Custom then
    self.BattleTargetController:SetTextByTransID(self.TemplateText, nil, table.unpack(self.Params))
  elseif self.TemplateType == _SP.DataManager.DataEnumTypeConfig.EBattleFieldTargetTemplateType.KillCount then
    local KilledCount, TotalCount = self:GetKilledCount()
    self.KilledCount = KilledCount
    self.TotalCount = TotalCount
    if 0 == TotalCount then
      bIsValid = false
    end
    self.BattleTargetController:SetTextByTransID(self.TemplateText, nil, KilledCount, TotalCount)
  elseif self.TemplateType == _SP.DataManager.DataEnumTypeConfig.EBattleFieldTargetTemplateType.MonsterName then
    local MonsterName = self:GetMonsterNameByInstanceID(self.Params[1])
    self.BattleTargetController:SetTextByTransID(self.TemplateText, _SP.LocalizeUtil.LocalizeMark(0), MonsterName)
  end
  if bIsValid and not self.BattleTargetController.bActive then
    self.BattleTargetController:Activate()
  end
end

function s_CSM_UIC_TraceInfo:GetKilledCount()
  if not self.BattleFieldModule then
    return 0, 0
  end
  return self.BattleFieldModule:GetKilledMonsterNumOfCurrentBattleLevel(), self.BattleFieldModule:GetMonsterNumOfCurrentBattleLevel()
end

function s_CSM_UIC_TraceInfo:GetMonsterNameByInstanceID(MonsterInstanceID)
  if not self.BattleMonsterSubModule or not MonsterInstanceID then
    return nil
  end
  local MonsterInfo = self.BattleMonsterSubModule:GetMonsterInfoByInstanceID(MonsterInstanceID)
  if not MonsterInfo then
    return nil
  end
  return MonsterInfo.Name
end

function s_CSM_UIC_TraceInfo:OnCoreTick(DeltaTime)
  if self.TemplateText and self.TemplateType == _SP.DataManager.DataEnumTypeConfig.EBattleFieldTargetTemplateType.KillCount then
    local KilledCount, TotalCount = self:GetKilledCount()
    if KilledCount ~= self.KilledCount or TotalCount ~= self.TotalCount then
      self:UpdateBattleTargetText()
    end
  end
end

local HiddenBattleTargetHUDSystemGroupList = {
  "MainHUD_ZombieWave",
  "MainHUD_Dungeon",
  "MainHUD_WantedPoster",
  "MainHUD_CharacterTutorial",
  "MainHUD_CombatTutorial"
}

function s_CSM_UIC_TraceInfo:CheckShowBattleTarget()
  if _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster then
    return false
  end
  for _, HUDSystemGroup in pairs(HiddenBattleTargetHUDSystemGroupList) do
    if _SP.SystemFunctionController:IsActiveGroup(HUDSystemGroup) or _SP.SystemFunctionController:IsGroupActivating(HUDSystemGroup) then
      return false
    end
  end
  return true
end

return s_CSM_UIC_TraceInfo
