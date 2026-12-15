local SM_Common_Barista = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Barista.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Barista/SMC_Common_Barista"):New()
SM_Common_Barista.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Barista/SL_Common_Barista"):New()

function SM_Common_Barista:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("SM_Common_Barista:OnInitialize")
end

function SM_Common_Barista:OnUnInitialize()
  _SP.Logger.Log("SM_Common_Barista:OnUnInitialize")
end

function SM_Common_Barista:NeedAutoTickSystem()
  return false
end

function SM_Common_Barista:EnterBarista()
  self.SubSystems.BaristaSystem:EnterBarista()
end

function SM_Common_Barista:LeaveBarista()
  self.SubSystems.BaristaSystem:LeaveBarista()
end

function SM_Common_Barista:ExecuteStageCommand(CommandName)
  self.SubSystems.BaristaSystem:ExecuteStageCommand(CommandName)
end

return SM_Common_Barista
