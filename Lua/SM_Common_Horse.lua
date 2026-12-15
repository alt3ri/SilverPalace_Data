local SM_Common_Horse = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Horse.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Horse/SMC_Common_Horse"):New()
SM_Common_Horse.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Horse/SL_Common_Horse"):New()

function SM_Common_Horse:OnInitialize(MainModuleConfig)
end

function SM_Common_Horse:OnUnInitialize()
end

function SM_Common_Horse:ChangeHorseSkin(PawnID, SkinID)
  local HorseInstanceManager = self:GetSubModuleSystem("HorseInstanceManager")
  if nil == HorseInstanceManager or type(HorseInstanceManager.ChangeHorseSkin) ~= "function" then
    _SP.Logger.LogWarn("SM_Common_Horse:ChangeHorseSkin HorseInstanceManager interface is unavailable")
    return false
  end
  return HorseInstanceManager:ChangeHorseSkin(PawnID, SkinID)
end

return SM_Common_Horse
