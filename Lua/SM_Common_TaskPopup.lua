local SM_Common_TaskPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_TaskPopup.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskPopup/SMC_Common_TaskPopup"):New()
SM_Common_TaskPopup.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskPopup/SL_Common_TaskPopup"):New()

function SM_Common_TaskPopup:OnInitialize(MainModuleConfig)
end

function SM_Common_TaskPopup:OnUnInitialize()
end

function SM_Common_TaskPopup:Exit()
  local TaskPopupSystem = self:GetSubModuleSystem("TaskPopup")
  if TaskPopupSystem then
    TaskPopupSystem:Exit()
  end
end

return SM_Common_TaskPopup
