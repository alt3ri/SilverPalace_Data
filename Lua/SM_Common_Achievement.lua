local SM_Common_Achievement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Achievement.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Achievement/SMC_Common_Achievement"):New()
SM_Common_Achievement.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Achievement/SL_Common_Achievement"):New()

function SM_Common_Achievement:OnConstruct(MainModuleConfig)
end

function SM_Common_Achievement:OnInitialize(MainModuleConfig)
end

function SM_Common_Achievement:OnUnInitialize()
end

function SM_Common_Achievement:InitNetData(WaitingList)
  return self:GetAchievementSystem():InitNetData(WaitingList)
end

function SM_Common_Achievement:IsNetDataValid()
  return self:GetAchievementSystem().bAchievementDataValid == true
end

function SM_Common_Achievement:GetAchievementSum()
  return self:GetAchievementSystem():GetAchievementSum()
end

function SM_Common_Achievement:GetCategoryInfo(CategoryID)
  return self:GetAchievementSystem():GetCategoryInfo(CategoryID)
end

function SM_Common_Achievement:GetGroupInfo(GroupID)
  return self:GetAchievementSystem():GetGroupInfo(GroupID)
end

function SM_Common_Achievement:GetAchievementInfo(AchievementID)
  return self:GetAchievementSystem():GetAchievementInfo(AchievementID)
end

function SM_Common_Achievement:GetAllClaimableAchievement()
  return self:GetAchievementSystem():GetAllClaimableAchievement()
end

function SM_Common_Achievement:ReqClaimAchievement(GroupList, AchievementList)
  return self:GetAchievementSystem():ReqClaimAchievement(GroupList, AchievementList)
end

function SM_Common_Achievement:RegisterAchievementUpdate(LuaObject, Callback)
  return self:GetAchievementSystem().OnAchievementUpdateDelegate:Register(LuaObject, Callback)
end

function SM_Common_Achievement:UnRegisterAchievementUpdate(BindID)
  return self:GetAchievementSystem().OnAchievementUpdateDelegate:UnRegister(BindID)
end

function SM_Common_Achievement:GetAchievementSystem()
  return self:GetSubModuleSystem("Achievement")
end

return SM_Common_Achievement
