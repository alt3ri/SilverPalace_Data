local s_CSM_G_StartFightGuideAction = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/ModuleSystem/GuideStepObjects/s_CSM_G_StepBase")
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")

function s_CSM_G_StartFightGuideAction:OnConstruct(parent_group_obj, entry_id, guide_cfg)
  self.Super.Super:OnConstruct(guide_cfg)
  self._entry_id = entry_id
  self._guide_step_cfg = guide_cfg
  self._parent_group_obj = parent_group_obj
  self._guide_start_delegate = parent_group_obj._OnCurrentGuideStart
  self._guide_stop_delegate = parent_group_obj._OnCurrentGuideStop
end

function s_CSM_G_StartFightGuideAction:OnInitialize()
end

function s_CSM_G_StartFightGuideAction:OnUnInitialize()
  self:MarkStepState(SubModuleConfig.StepState.Destroyed)
end

function s_CSM_G_StartFightGuideAction:_Reset()
  self._entry_id = -1
  self._guide_step_cfg = nil
end

function s_CSM_G_StartFightGuideAction:_CallGuideStartDelegate(entry_id, guide_cfg)
  self._guide_start_delegate(self._parent_group_obj, entry_id, guide_cfg, _SP.DataManager.DataEnumTypeConfig.GuideStepType.FightGuide)
end

function s_CSM_G_StartFightGuideAction:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  self._guide_stop_delegate(self._parent_group_obj, entry_id, guide_cfg, reason, reason_param, _SP.DataManager.DataEnumTypeConfig.GuideStepType.FightGuide)
end

function s_CSM_G_StartFightGuideAction:StartGuide()
  _SP.Logger.LogFormat("[Guide] s_CSM_G_StartFightGuideAction:StartGuide: entry_id = %q", self._entry_id)
  if self._guide_step_cfg == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_StartFightGuideAction:StartGuide: C_GuideStepTable row not found by id = %q", self._entry_id)
    self:MarkStepState(SubModuleConfig.StepState.Finished)
    return false
  end
  self:MarkStepState(SubModuleConfig.StepState.Running)
  local BattleGuideModule = _SP.ModuleManager:GetSubModule("FightGuide")
  if nil == BattleGuideModule then
    self:MarkStepState(SubModuleConfig.StepState.Finished)
    return false
  end
  local fight_guide_id = tonumber(self._guide_step_cfg.StepParams)
  BattleGuideModule:StartGuide(fight_guide_id)
  self:_CallGuideStartDelegate(self._entry_id, self._guide_step_cfg)
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal, nil)
  return true
end

function s_CSM_G_StartFightGuideAction:IsGuiding(id)
  if self._entry_id < 0 or self._guide_step_cfg == nil then
    return false
  end
  return type(id) ~= "number" or self._entry_id == id or self._guide_step_cfg.ID == id
end

function s_CSM_G_StartFightGuideAction:GetEntryID()
  return self._entry_id
end

function s_CSM_G_StartFightGuideAction:GetGuideConfig()
  return self._guide_step_cfg
end

function s_CSM_G_StartFightGuideAction:IsNeedTimer()
  return false
end

function s_CSM_G_StartFightGuideAction:StartTimer()
  return true
end

function s_CSM_G_StartFightGuideAction:GetTimeElapsed()
  return 0
end

function s_CSM_G_StartFightGuideAction:GetTimeElapsedPercent()
  return 0
end

function s_CSM_G_StartFightGuideAction:IsMinDurationElapsed()
  return false
end

function s_CSM_G_StartFightGuideAction:StopGuide(reason, reason_param)
  if not self:IsGuiding() then
    return false
  end
  local entry_id, guide_cfg = self._entry_id, self._guide_step_cfg
  _SP.Logger.LogFormat("[Guide] s_CSM_G_StartFightGuideAction:StopGuide: entry_id = %q, guide_id = %q, reason = %q(%q)", entry_id, guide_cfg.ID, reason, type(reason_param) == "table" and _SP.SPUtil.TableToString(reason_param, 3) or reason_param)
  self:_Reset()
  self:MarkStepState(SubModuleConfig.StepState.Finished)
  self:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  return true
end

function s_CSM_G_StartFightGuideAction:GetInterval(guide_stop_reason)
  return _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.GuideStopReason, guide_stop_reason) and self._guide_interval_map[guide_stop_reason] or 0
end

function s_CSM_G_StartFightGuideAction:SetInterval(interval, ...)
end

function s_CSM_G_StartFightGuideAction:GM_ForceFinishStep()
  if not self:IsGuiding() then
    _SP.Logger.LogWarn("[Guide] GM_ForceFinishStep failed: Not running, entry_id=%s", tostring(self._entry_id))
    return false
  end
  _SP.Logger.LogFormat("[Guide] GM_ForceFinishStep: entry_id=%s", tostring(self._entry_id))
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal, nil)
  return true
end

function s_CSM_G_StartFightGuideAction:GM_GetStepStatus()
  local status = {
    entry_id = self._entry_id,
    is_guiding = self:IsGuiding(),
    desired_key_pressed = false,
    system_active_state = false
  }
  return status
end

return s_CSM_G_StartFightGuideAction
