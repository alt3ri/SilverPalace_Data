local SM_Common_SkillUIMgr = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_SkillUIMgr.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SMC_Common_SkillUIMgr"):New()
SM_Common_SkillUIMgr.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SL_Common_SkillUIMgr"):New()

function SM_Common_SkillUIMgr:OnConstruct(MainModuleConfig)
end

function SM_Common_SkillUIMgr:OnInitialize(MainModuleConfig)
end

function SM_Common_SkillUIMgr:OnUnInitialize()
end

function SM_Common_SkillUIMgr:NeedAutoTickSystem()
  return true
end

function SM_Common_SkillUIMgr:GetOverrideUltSkillPer()
  local SkillUIControl = self:GetSubSystem()
  if not SkillUIControl then
    _SP.Logger.LogError("SM_Common_SkillUIMgr:GetOverrideUltSkillPer: SkillUIControl is nil")
    return false
  end
  return SkillUIControl:GetOverrideUltSkillPer()
end

function SM_Common_SkillUIMgr:GetOverrideUltSkillCD()
  local SkillUIControl = self:GetSubSystem()
  if not SkillUIControl then
    _SP.Logger.LogError("SM_Common_SkillUIMgr:GetOverrideUltSkillCD: SkillUIControl is nil")
    return false
  end
  return SkillUIControl:GetOverrideUltSkillCD()
end

function SM_Common_SkillUIMgr:GetSubSystem()
  local SkillUIControl = self:GetSubModuleSystem("SkillUIControl")
  return SkillUIControl or nil
end

function SM_Common_SkillUIMgr:GetCurrentSkillSystem()
  if not self:GetSubSystem() then
    return nil
  end
  return self:GetSubSystem():GetCurrentSkillSystem()
end

return SM_Common_SkillUIMgr
