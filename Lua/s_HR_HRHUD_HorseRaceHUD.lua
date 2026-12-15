local s_HR_HRHUD_HorseRaceHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HR_HRHUD_HorseRaceHUD:OnConstruct(waitingList)
  self.CurTrackID = 0
  self.Delegate_OnFailGetMedal = _SP.DeclarationUtil.LuaDelegate()
  self.MultiDelegate_InitDataFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_HR_HRHUD_HorseRaceHUD:OnInitialize(waitingList)
  self.HorseRaceGameplayModule = self:GetOtherSubModule("HorseRaceGameplay")
  self.HorseRaceHudSystemModule = self:GetOtherSubModule("HorseRaceHudSystem")
end

function s_HR_HRHUD_HorseRaceHUD:OnUnInitialize()
end

function s_HR_HRHUD_HorseRaceHUD:OnActive()
end

function s_HR_HRHUD_HorseRaceHUD:OnClear(waitingList)
end

function s_HR_HRHUD_HorseRaceHUD:InitData()
  if not self.HorseRaceGameplayModule then
    return
  end
  self.CurTrackID = self.HorseRaceGameplayModule:GetTrackID()
end

function s_HR_HRHUD_HorseRaceHUD:GetBestScore()
  if not self.HorseRaceGameplayModule then
    return 0
  end
  return self.HorseRaceGameplayModule:GetPersonalBest()
end

function s_HR_HRHUD_HorseRaceHUD:GetCurTrackID()
  return self.CurTrackID
end

function s_HR_HRHUD_HorseRaceHUD:RegisterInitDataFinish(LuaObject, Callback, ...)
  return self.MultiDelegate_InitDataFinish:Register(LuaObject, Callback, ...)
end

function s_HR_HRHUD_HorseRaceHUD:UnRegisterInitDataFinish(Handle)
  self.MultiDelegate_InitDataFinish:UnRegister(Handle)
end

return s_HR_HRHUD_HorseRaceHUD
