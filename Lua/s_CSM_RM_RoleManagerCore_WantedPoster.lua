local s_CSM_RM_RoleManagerCore_WantedPoster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ChangeCharacterResultType_Fail_SystemStateForbidden = 2

function s_CSM_RM_RoleManagerCore_WantedPoster:OnConstruct(waitingList)
end

function s_CSM_RM_RoleManagerCore_WantedPoster:OnInitialize(waitingList)
end

function s_CSM_RM_RoleManagerCore_WantedPoster:OnActive()
end

function s_CSM_RM_RoleManagerCore_WantedPoster:OnClear(waitingList)
end

function s_CSM_RM_RoleManagerCore_WantedPoster:OnUnInitialize()
end

function s_CSM_RM_RoleManagerCore_WantedPoster:ChangeCharacter(character_index)
  local WPGameplayModule = _SP.ModuleManager.CurrentModule:GetSubModule("WantedPosterGameplay")
  if WPGameplayModule and WPGameplayModule:GetWPMainControlOrNot() then
    local ToastID = 1910000209
    if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Fight then
      local CharOperator = self:GetSubModuleOtherSystem("CharacterOperatorSystem")
      local CastResult = CharOperator.RoleManager:TryCastRoguelikeSpecialSkill(character_index - 1, _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(0, 0, 0)))
      if CastResult == UE.ESPRoguelikeSpecialSkillCastResult.FailNotEnoughEnergy then
        ToastID = 1910000210
      elseif CastResult == UE.ESPRoguelikeSpecialSkillCastResult.FailChangeCharacterCasting then
        ToastID = 1910000310
      else
        ToastID = -1
      end
    end
    if 1 ~= character_index and ToastID > 0 then
      local Popup = self:GetOtherSubModule("Popup")
      if Popup then
        Popup:ShowToastWidgetByID(ToastID)
      end
    end
    _SP.Logger.LogFormat("RoleManagerCore_WantedPoster:ChangeCharacter WP_Forbidden index: %d", character_index)
    return ChangeCharacterResultType_Fail_SystemStateForbidden
  end
  return self:GetSubModuleOtherSystem("CharacterOperatorSystem"):ChangeCharacter(character_index)
end

return s_CSM_RM_RoleManagerCore_WantedPoster
