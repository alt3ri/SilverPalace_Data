local lt_Common_TaskSystem_Action_Base = {}
local SubModuleConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")

function lt_Common_TaskSystem_Action_Base:OnConstruct(ActionConfig, ParentSystem, ParentSubModule, ...)
  self.Delegate_OnActionActionOver = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnActionCreatingOver = _SP.DeclarationUtil.LuaDelegate()
  self.Delegate_OnActionLoadingOver = _SP.DeclarationUtil.LuaDelegate()
  self.ParentSubModule = ParentSubModule
  self.ParentSystem = ParentSystem
  self.TaskInfoUtil = require("Module/CommonSubModule/SubModule_TaskSystem/Util/TaskInfoUtil")
  self.ActionConfig = ActionConfig
  self.LoadingFinish = false
  self.CreatingFinish = false
  self.DebugLineColor_Pink = {
    x = 1.0,
    y = 0.75,
    z = 0.8,
    w = 1.0
  }
  self.DebugTextOffset = _SP.BaseType.FVector:new(50, 50, 50)
end

function lt_Common_TaskSystem_Action_Base:OnTimeOutTimerOn()
  local CurrentState = self:GetCurrentState()
  if CurrentState == SubModuleConfig.ActionState.Loading then
    _SP.Logger.Log("lt_Common_TaskSystem_Action_Base:OnTimeOutTimerOn Loading TimeOut ActionID : %s", tostring(self.ParentAction.ActionID))
    self:OnLoadingOver_Base()
  elseif CurrentState == SubModuleConfig.ActionState.Creating then
    _SP.Logger.Log("lt_Common_TaskSystem_Action_Base:OnTimeOutTimerOn Creating TimeOut ActionID : %s", tostring(self.ParentAction.ActionID))
    self:OnCreatingOver_Base()
  elseif CurrentState == SubModuleConfig.ActionState.Settlement then
    _SP.Logger.Log("lt_Common_TaskSystem_Action_Base:OnTimeOutTimerOn Settlement TimeOut ActionID : %s", tostring(self.ParentAction.ActionID))
  end
end

function lt_Common_TaskSystem_Action_Base:GetCurrentState()
  return self.ParentAction.CurrentState
end

function lt_Common_TaskSystem_Action_Base:CheckCurrentState(TargetState)
  return self:GetCurrentState() == TargetState
end

function lt_Common_TaskSystem_Action_Base:CheckWorldStateIsNormal()
  local WorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  return WorldState == UE.EWorldState.EWS_Normal
end

function lt_Common_TaskSystem_Action_Base:OnCoreTick_ActionBase(DeltaTime)
  self:OnCoreTick(DeltaTime)
end

function lt_Common_TaskSystem_Action_Base:OnCoreTick(DeltaTime)
end

function lt_Common_TaskSystem_Action_Base:OnConstruct_CallFromParent(...)
  self:OnConstruct_CallFromBase(self.ActionConfig, self.ParentSystem, self.ParentSubModule, ...)
end

function lt_Common_TaskSystem_Action_Base:OnConstruct_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:StartLoading_Base(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_Base:Action Loading BEGIN.")
  self.LoadingFinish = false
  self:StartLoading_CallFromBase(...)
  if self.ParentSystem.TaskInfoSystemLoadMode == self.ParentSystem.SubModuleConfig.TaskInfoSystemLoadMode.FastMode then
    self:OnLoadingOver_Base(...)
  end
end

function lt_Common_TaskSystem_Action_Base:StartLoading_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:OnLoadingOver_Base(...)
  if not self.LoadingFinish then
    self:LevelActionLog("lt_Common_TaskSystem_Action_Base:Action Loading OVER.")
    self:OnLoadingOver_CallFromBase(...)
    self.Delegate_OnActionLoadingOver:ExecuteIfBind()
    self.LoadingFinish = true
  end
end

function lt_Common_TaskSystem_Action_Base:OnLoadingOver_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:StartCreating_Base(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_Base:Action Creating BEGIN.")
  self.CreatingFinish = false
  self:StartCreating_CallFromBase()
  if self.ParentSystem.TaskInfoSystemLoadMode == self.ParentSystem.SubModuleConfig.TaskInfoSystemLoadMode.FastMode then
    self:OnCreatingOver_Base(...)
  end
end

function lt_Common_TaskSystem_Action_Base:StartCreating_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:TryGetCurrentProgress()
  return 1, 0
end

function lt_Common_TaskSystem_Action_Base:OnCreatingOver_Base(...)
  if not self.CreatingFinish then
    self:LevelActionLog("lt_Common_TaskSystem_Action_Base:Action Creating OVER.")
    self:OnCreatingOver_CallFromBase(...)
    self.Delegate_OnActionCreatingOver:ExecuteIfBind()
    self.CreatingFinish = true
  end
end

function lt_Common_TaskSystem_Action_Base:OnCreatingOver_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:StartAction_Base(...)
  self:StartAction_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:StartAction_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:OnActionEnd_Base(...)
  self.ParentSystem.TickManager:UnRegisterTickObject(self)
  self:OnActionEnd_CallFromBase(...)
  self.Delegate_OnActionActionOver:ExecuteIfBind()
end

function lt_Common_TaskSystem_Action_Base:OnActionEnd_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:OnPreDestroy_Base(...)
end

function lt_Common_TaskSystem_Action_Base:OnPreDestroy_CallFromBase(...)
end

function lt_Common_TaskSystem_Action_Base:ActionSettlement_Base()
end

function lt_Common_TaskSystem_Action_Base:ActionSettlement_CallFromBase()
end

function lt_Common_TaskSystem_Action_Base:ActionSettlementOver_Base()
  self:ActionSettlementOver_CallFromBase()
end

function lt_Common_TaskSystem_Action_Base:ActionSettlementOver_CallFromBase()
end

function lt_Common_TaskSystem_Action_Base:OnUnInitialize_Base(...)
  _SP.Logger.LogWithGFrameNumber("lt_Common_TaskSystem_Action_Base:OnUnInitialize_Base ActionID : %s , CurrentState : %s", tostring(self.ParentAction.ActionID), tostring(self:GetCurrentState()))
  self.ParentSystem.TickManager:UnRegisterTickObject(self)
  self:OnUnInitialize_CallFromBase()
end

function lt_Common_TaskSystem_Action_Base:OnUnInitialize_CallFromBase()
end

function lt_Common_TaskSystem_Action_Base:LevelActionLogWarn(...)
  local LogStr = ""
  if self.ParentAction == nil then
    LogStr = string.format("LevelActionLogWarn LevelActionID : %s , LevelActionType : %s , Content : %s", tostring(nil), tostring(nil), tostring(string.format(...)))
  else
    LogStr = string.format("LevelActionLogWarn LevelActionID : %s , LevelActionType : %s , Content : %s", tostring(self.ParentAction.ActionID), tostring(self.ParentAction.ActionTypeID), tostring(string.format(...)))
  end
  _SP.Logger.LogWarn(LogStr)
  if self.ParentSystem:GetEnableDebug() == true then
    self.ParentSystem:ShowTaskErrorPanel(LogStr)
  end
end

function lt_Common_TaskSystem_Action_Base:LevelActionLog(...)
  if self.ParentSystem:GetEnableDebug() == false then
    return
  end
  local LogStr = ""
  if self.ParentAction == nil then
    LogStr = string.format("LevelActionLog LevelActionID : %s , LevelActionType : %s , Content : %s", tostring(nil), tostring(nil), tostring(string.format(...)))
  else
    LogStr = string.format("LevelActionLog LevelActionID : %s , LevelActionType : %s , Content : %s", tostring(self.ParentAction.ActionID), tostring(self.ParentAction.ActionTypeID), tostring(string.format(...)))
  end
  _SP.Logger.LogWithGFrameNumber(LogStr)
end

function lt_Common_TaskSystem_Action_Base:GetLoadingLog()
end

return lt_Common_TaskSystem_Action_Base
