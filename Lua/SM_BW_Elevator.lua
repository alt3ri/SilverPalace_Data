local SM_BW_Elevator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_Elevator.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Elevator/SMC_BW_Elevator"):New()
SM_BW_Elevator.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_Elevator/SL_BW_Elevator"):New()

function SM_BW_Elevator:NeedAutoTickSystem()
  return false
end

function SM_BW_Elevator:OnConstruct(MainModuleConfig)
end

function SM_BW_Elevator:OnInitialize(MainModuleConfig)
end

function SM_BW_Elevator:OnUnInitialize()
end

function SM_BW_Elevator:CheckPlayerInElevator()
  local ElevatorManager = self:GetSubModuleSystem("Manager")
  if nil == ElevatorManager then
    return false
  end
  return ElevatorManager:CheckPlayerInElevator() == true
end

return SM_BW_Elevator
