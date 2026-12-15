local s_LoginV1_PSNBind_System = _SP.MakeClass("Module/ModuleBase/GameSubModuleSystemBase")

function s_LoginV1_PSNBind_System:OnInitialize()
  _SP.Logger.Log("[PSNBind] s_LoginV1_PSNBind_System:OnInitialize")
end

function s_LoginV1_PSNBind_System:OnUnInitialize()
  _SP.Logger.Log("[PSNBind] s_LoginV1_PSNBind_System:OnUnInitialize")
end

return s_LoginV1_PSNBind_System
