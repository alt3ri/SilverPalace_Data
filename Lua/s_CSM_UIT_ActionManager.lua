local s_CSM_UIT_ActionManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIT_ActionManager:OnConstruct()
  self.bIsExecuting = false
  self.ActionData = nil
  self.FlowData = nil
  self.json = require("Util/Json/dkjson")
end

function s_CSM_UIT_ActionManager:OnInitialize()
  self.StepManager = self:GetSubModuleOtherSystem("StepManager")
end

function s_CSM_UIT_ActionManager:ExecuteAction(ActionData, FlowData)
  self.ActionData = ActionData
  self.FlowData = FlowData
  self.bIsExecuting = true
  _SP.Logger.Log("[UITests][ActionManager] ========== \229\188\128\229\167\139\230\137\167\232\161\140 Action ==========")
  _SP.Logger.Log("[UITests][ActionManager] UserWidget: " .. tostring(self.ActionData.UserWidget))
  _SP.Logger.Log("[UITests][ActionManager] Call: " .. tostring(self.ActionData.Call))
  _SP.Logger.Log("[UITests][ActionManager] Args: " .. tostring(self.ActionData.Args))
  if self.ActionData and self.ActionData.UserWidget and self.ActionData.Call then
    local umgJsonPath = string.format("Script/JsonDefine/UITests/UMG/UITests_%s.json", self.ActionData.UserWidget)
    _SP.Logger.Log("[UITests][ActionManager] \229\138\160\232\189\189 UMG \233\133\141\231\189\174: " .. umgJsonPath)
    local umgJsonStr = _SP.LoadManager:LoadFileToString(umgJsonPath, "UITests", _SP.PathUtil.DirectoryType.Content)
    if umgJsonStr and "" ~= umgJsonStr then
      local umgConfig = self.json.decode(umgJsonStr)
      if umgConfig and umgConfig.Actions then
        _SP.Logger.Log("[UITests][ActionManager] UMG \233\133\141\231\189\174\229\138\160\232\189\189\230\136\144\229\138\159, SubModuleName: " .. tostring(umgConfig.SubModuleName) .. ", WidgetName: " .. tostring(umgConfig.WidgetName))
        local TargetWidget = self:FindUserWidget(umgConfig.SubModuleName, umgConfig.WidgetName)
        if TargetWidget then
          _SP.Logger.Log("[UITests][ActionManager] Widget \230\159\165\230\137\190\230\136\144\229\138\159: " .. tostring(umgConfig.WidgetName))
          local targetActionConfig = umgConfig.Actions[self.ActionData.Call]
          if targetActionConfig and targetActionConfig.Steps and #targetActionConfig.Steps > 0 then
            _SP.Logger.Log("[UITests][ActionManager] \230\137\190\229\136\176 Action \233\133\141\231\189\174, Step \230\149\176\233\135\143: " .. tostring(#targetActionConfig.Steps))
            self.StepManager:ExecuteSteps(TargetWidget, targetActionConfig.Steps, ActionData.Args, umgConfig.SubModuleName, targetActionConfig.DelayTickCount, umgConfig.WidgetName)
            return
          else
            _SP.Logger.LogError("[UITests][ActionManager] \230\156\170\230\137\190\229\136\176 Action \231\154\132 Steps \233\133\141\231\189\174: " .. self.ActionData.Call)
          end
        else
          _SP.Logger.LogError("[UITests][ActionManager] Widget \230\159\165\230\137\190\229\164\177\232\180\165: " .. umgConfig.WidgetName)
        end
      else
        _SP.Logger.LogError("[UITests][ActionManager] UMG \233\133\141\231\189\174\230\151\160\230\149\136: " .. umgJsonPath)
      end
    else
      _SP.Logger.LogError("[UITests][ActionManager] UMG \233\133\141\231\189\174\230\150\135\228\187\182\229\138\160\232\189\189\229\164\177\232\180\165: " .. umgJsonPath)
    end
  end
end

function s_CSM_UIT_ActionManager:FinishAction()
  _SP.Logger.Log("[UITests][ActionManager] ========== Action \230\137\167\232\161\140\229\174\140\230\136\144 ==========")
  _SP.Logger.Log("[UITests][ActionManager] UserWidget: " .. tostring(self.ActionData.UserWidget) .. ", Call: " .. tostring(self.ActionData.Call))
  self.bIsExecuting = false
  local FlowManager = self:GetSubModuleOtherSystem("FlowManager")
  if FlowManager then
    FlowManager:OnActionFinished()
  end
end

function s_CSM_UIT_ActionManager:OnUnInitialize()
  if self.bIsExecuting then
    self:FinishAction()
  end
  self.json = nil
end

function s_CSM_UIT_ActionManager:FindUserWidget(SubModuleName, WidgetName)
  local TargetSM = self:GetOtherSubModule(SubModuleName)
  if not TargetSM then
    _SP.Logger.LogError("s_CSM_UIT_ActionManager: TargetSubModule is nil for Action: " .. self.ActionData.Call .. " SubModuleName: " .. SubModuleName)
    return nil
  end
  local TargetVM = TargetSM:GetViewModel()
  if not TargetVM then
    _SP.Logger.LogError("s_CSM_UIT_ActionManager: TargetViewModel is nil for Action: " .. self.ActionData.Call .. " SubModuleName: " .. SubModuleName)
    return nil
  end
  return TargetVM:GetWidgetBlueprintObject(WidgetName)
end

return s_CSM_UIT_ActionManager
