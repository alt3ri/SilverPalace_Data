local s_VATT_VATP_VATPreview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_VATT_VATP_VATPreview:OnConstruct()
end

function s_VATT_VATP_VATPreview:OnInitialize()
  _SP.ModuleManager.CurrentModule:GetSubModule("SM_Common_VATSingleAvatar"):PreOrderAllAvatarGroup()
end

function s_VATT_VATP_VATPreview:OnUnInitialize()
end

function s_VATT_VATP_VATPreview:OnCoreTick(DeltaTime)
  local VATSubModule = _SP.ModuleManager.CurrentModule:GetSubModule("SM_Common_VATSingleAvatar")
  _SP.ModuleManager.CurrentModule:GetSubModule("SM_Common_VATSingleAvatar"):UnitTestActorGetShowSocketLocation()
  VATSubModule:PrintPlatformInfo()
  VATSubModule:DetectAndShowNearbyTestInstance(500, 30)
end

return s_VATT_VATP_VATPreview
