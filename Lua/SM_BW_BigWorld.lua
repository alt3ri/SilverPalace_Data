local SM_BW_BigWorld = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_BigWorld.SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_BigWorld/SMC_BW_BigWorld")

function SM_BW_BigWorld:OnConstruct(MainModuleConfig)
end

function SM_BW_BigWorld:OnInitialize()
  self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
end

function SM_BW_BigWorld:OnSubModuleWaitingOver()
end

function SM_BW_BigWorld:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  local SwitchState = UE.ESPGameMainLevelSwitchState
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
end

function SM_BW_BigWorld:OnUnInitialize()
end

function SM_BW_BigWorld:NeedAutoTickSystem()
  return false
end

return SM_BW_BigWorld
