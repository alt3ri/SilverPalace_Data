local SMC_Common_RoleManager = {}
SMC_Common_RoleManager.SubSystemDispatcher = {
  [_SP.CommonDefine.ModuleType.BattleArea] = "RoleManagerCore_Debug",
  [_SP.CommonDefine.ModuleType.WantedPoster] = "RoleManagerCore_WantedPoster",
  default = "CharacterOperatorSystem"
}
setmetatable(SMC_Common_RoleManager.SubSystemDispatcher, {
  __index = function(self, key)
    local subSystemName = rawget(self, key)
    if subSystemName then
      return subSystemName
    end
    return rawget(self, "default")
  end
})
SMC_Common_RoleManager.StickKeyTime = 0.25
SMC_Common_RoleManager.ObserveEffectID = 360002
SMC_Common_RoleManager.CommonCameraRotationEffectID = 36008
SMC_Common_RoleManager.NPCExposeWarningEffectID = 36011
SMC_Common_RoleManager.ChangeRoleCDTime = 0.4
SMC_Common_RoleManager.CharacterSwitchAudioID = 120011
SMC_Common_RoleManager.HPIncreaseEffectID = 50000
return SMC_Common_RoleManager
