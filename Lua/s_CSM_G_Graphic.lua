local s_CSM_G_Graphic = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepObjects/s_CSM_G_StepBase")
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")
local GuideStepBlockReason = SubModuleConfig.GuideStepBlockReason

function s_CSM_G_Graphic:OnConstruct(parent_group_obj, step_id, guide_cfg)
  self.Super.Super:OnConstruct(guide_cfg)
  self._step_id = step_id
  self._guide_step_cfg = guide_cfg
  self._parent_group_obj = parent_group_obj
  self._guide_step_start_delegate = parent_group_obj._OnCurrentGuideStepStart
  self._guide_step_stop_delegate = parent_group_obj._OnCurrentGuideStepStop
  local dispatcher = parent_group_obj and parent_group_obj._dispatcher_system or nil
  local main_module = dispatcher and dispatcher.ParentSubModule and dispatcher.ParentSubModule.MainModule or nil
  self._guide_tips_module = main_module and main_module:GetSubModule("GuideModule") or nil
  if self._guide_tips_module then
    self._guide_tips_system_active_delegate_handle = self._guide_tips_module:RegisterGuideTipsSystemActiveDelegate(self, self.OnGuideTipsSystemActive)
  end
  self:_InitGuideInterval()
end

function s_CSM_G_Graphic:OnInitialize()
end

function s_CSM_G_Graphic:OnUnInitialize()
  if self._guide_tips_module and self._guide_tips_system_active_delegate_handle then
    self._guide_tips_module:UnRegisterGuideTipsSystemActiveDelegate(self._guide_tips_system_active_delegate_handle)
    self._guide_tips_system_active_delegate_handle = nil
  end
  self:MarkStepState(SubModuleConfig.StepState.Destroyed)
  self:_Reset()
end

function s_CSM_G_Graphic:_InitGuideInterval()
  self._guide_interval_map = {}
  for _, reason in pairs(_SP.DataManager.DataEnumTypeConfig.GuideStopReason) do
    self._guide_interval_map[reason] = self.INTERVAL_MIN
  end
end

function s_CSM_G_Graphic:_Reset()
  self._step_id = -1
  self._guide_step_cfg = nil
end

function s_CSM_G_Graphic:_CallGuideStartDelegate(entry_id, guide_cfg)
  self._guide_step_start_delegate(self._parent_group_obj, entry_id, guide_cfg, _SP.DataManager.DataEnumTypeConfig.GuideStepType.Graphic)
end

function s_CSM_G_Graphic:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  self._guide_step_stop_delegate(self._parent_group_obj, entry_id, guide_cfg, reason, reason_param, _SP.DataManager.DataEnumTypeConfig.GuideStepType.Graphic)
end

function s_CSM_G_Graphic:CheckGuideStepExecute(WidgetFinder)
  local SystemFuncType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GuideTipsUI
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFuncType) or not _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFuncType) then
    return false, GuideStepBlockReason.SystemSwitching
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local GameplaySystemDispatcher = CurrentModule and CurrentModule:GetSubModule("GameplaySystemDispatcher") or nil
  if GameplaySystemDispatcher and GameplaySystemDispatcher:IsActivatingOrActived() then
    return false, GuideStepBlockReason.GameplayActivating
  end
  if _SP.UIManager and _SP.UIManager:IsTransitioning() or _SP.SceneManager and _SP.SceneManager:IsLoading() then
    return false, GuideStepBlockReason.Transitioning
  end
  return true, GuideStepBlockReason.None
end

function s_CSM_G_Graphic:StartGuide()
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Graphic:StartGuide: entry_id = %q", self._step_id)
  if self._guide_step_cfg == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Graphic:StartGuide: C_GuideStepTable row not found by id = %q", self._step_id)
    self:MarkStepState(SubModuleConfig.StepState.Finished)
    return false
  end
  self:MarkStepState(SubModuleConfig.StepState.Running)
  if self:IsForced() then
    local input_lock_mgr = self:_GetInputLockMgr()
    if input_lock_mgr then
      input_lock_mgr:HoldGuideInputLock(self._step_id, "GuideTipsActivating")
    end
  end
  self:_CallGuideStartDelegate(self._step_id, self._guide_step_cfg)
  return true
end

function s_CSM_G_Graphic:OnGuideTipsSystemActive(guide_step_id)
  if guide_step_id ~= self._step_id or self:GetStepState() ~= SubModuleConfig.StepState.Running then
    return
  end
  local input_lock_mgr = self:_GetInputLockMgr()
  if input_lock_mgr then
    input_lock_mgr:ReleaseGuideInputLock(self._step_id)
  end
end

function s_CSM_G_Graphic:IsForced()
  return self._guide_step_cfg ~= nil and 1 == self._guide_step_cfg.IsForce
end

function s_CSM_G_Graphic:IsGuiding(id)
  if self._step_id < 0 or self._guide_step_cfg == nil then
    return false
  end
  return type(id) ~= "number" or self._step_id == id or self._guide_step_cfg.ID == id
end

function s_CSM_G_Graphic:GetEntryID()
  return self._step_id
end

function s_CSM_G_Graphic:GetGuideConfig()
  return self._guide_step_cfg
end

function s_CSM_G_Graphic:IsNeedTimer()
  return false
end

function s_CSM_G_Graphic:StartTimer()
  return true
end

function s_CSM_G_Graphic:GetTimeElapsed()
  return 0
end

function s_CSM_G_Graphic:GetTimeElapsedPercent()
  return 0
end

function s_CSM_G_Graphic:IsMinDurationElapsed()
  return false
end

function s_CSM_G_Graphic:StopGuide(reason, reason_param)
  if not self:IsGuiding() then
    return false
  end
  local entry_id, guide_cfg = self._step_id, self._guide_step_cfg
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Graphic:StopGuide: entry_id = %q, guide_id = %q, reason = %q(%q)", entry_id, guide_cfg.ID, reason, type(reason_param) == "table" and _SP.SPUtil.TableToString(reason_param, 3) or reason_param)
  self:TrackDataReport_GuideStop(entry_id, reason)
  self:MarkStepState(SubModuleConfig.StepState.Finished)
  self:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  return true
end

function s_CSM_G_Graphic:GetInterval(guide_stop_reason)
  return _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.GuideStopReason, guide_stop_reason) and self._guide_interval_map[guide_stop_reason] or 0
end

function s_CSM_G_Graphic:SetInterval(interval, ...)
end

function s_CSM_G_Graphic:GM_ForceFinishStep()
  if not self:IsGuiding() then
    _SP.Logger.LogWarn("[Guide] GM_ForceFinishStep failed: Not running, entry_id=%s", tostring(self._step_id))
    return false
  end
  _SP.Logger.LogFormat("[Guide] GM_ForceFinishStep: entry_id=%s", tostring(self._step_id))
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal, nil)
  return true
end

function s_CSM_G_Graphic:GM_GetStepStatus()
  local status = {
    entry_id = self._step_id,
    is_guiding = self:IsGuiding(),
    desired_key_pressed = false,
    system_active_state = false
  }
  return status
end

function s_CSM_G_Graphic:TrackDataReport_GuideStop(GuideID, EndReason)
end

return s_CSM_G_Graphic
