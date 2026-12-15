local lt_Common_TaskSystem_Action_MovePlayerPosition = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_MovePlayerPosition:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_MovePlayerPosition:OnConstruct_CallFromBase client_param1 : %s client_param2 : %s", tostring(ActionConfig.client_param1), tostring(ActionConfig.client_param2))
  local param1 = ActionConfig.client_param1
  if nil ~= param1 then
    local ParamArr = _SP.SPUtil.split(param1, ",")
    if nil ~= ParamArr and 3 == #ParamArr then
      self.TargetPosition = _SP.BaseType.FVector:new(tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3]))
    end
  else
    self.TargetPosition = _SP.BaseType.FVector:new(0, 0, 0)
  end
  local param2 = ActionConfig.client_param2
  if nil ~= param2 then
    local ParamArr2 = _SP.SPUtil.split(param2, ",")
    if nil ~= ParamArr2 and 3 == #ParamArr2 then
      self.TargetRotation = _SP.BaseType.FRotator:new(tonumber(ParamArr2[1]), tonumber(ParamArr2[2]), tonumber(ParamArr2[3]))
    end
  else
    self.TargetRotation = _SP.BaseType.FRotator:new(0, 0, 0)
  end
end

function lt_Common_TaskSystem_Action_MovePlayerPosition:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_MovePlayerPosition:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_MovePlayerPosition:StartAction_CallFromBase(...)
  local TargetTransform = _SP.TypeConversion.NewTransform(self.TargetPosition, self.TargetRotation)
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if not RoleManager then
    _SP.Logger.LogWarn(string.format("lt_Common_TaskSystem_Action_MovePlayerPosition:StartAction_CallFromBase RoleManager is nil, return"))
    return
  end
  RoleManager:TeleportCurrentCharacter(TargetTransform, true)
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_MovePlayerPosition
