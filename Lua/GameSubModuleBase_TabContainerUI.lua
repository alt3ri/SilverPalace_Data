local TabManagerClass = require("Module/ModuleBase/GameSubModuleBase_TabManager")
local GameSubModuleBase_TabContainerUI = _SP.MakeClass("Module/ModuleBase/GameSubModuleBase_UI")
local BaseClass = GameSubModuleBase_TabContainerUI.Super

function GameSubModuleBase_TabContainerUI:OnConstruct_SubModuleBase(MainModuleConfig, SubModulePath, MainModule, WaitingList)
  self.TabManager = TabManagerClass.New(MainModule, self, SubModulePath)
  BaseClass.OnConstruct_SubModuleBase(self, MainModuleConfig, SubModulePath, MainModule, WaitingList)
end

function GameSubModuleBase_TabContainerUI:OnInitialize_SubModuleBase(MainModuleConfig, WaitingList)
  BaseClass.OnInitialize_SubModuleBase(self, MainModuleConfig, WaitingList)
  self.TabManager:OnContainerInitialize(WaitingList)
end

function GameSubModuleBase_TabContainerUI:OnSubModuleActive_SubModuleBase(WaitingList)
  BaseClass.Super.OnSubModuleActive_SubModuleBase(self, WaitingList)
  if self.HandleProxy == nil then
    self.TabManager:OnContainerActive()
  end
end

function GameSubModuleBase_TabContainerUI:OnCoreTick_SubModuleBase(DeltaTime)
  BaseClass.OnCoreTick_SubModuleBase(self, DeltaTime)
  self.TabManager:OnContainerTick(DeltaTime)
end

function GameSubModuleBase_TabContainerUI:OnSubModuleClear_SubModuleBase(WaitingList)
  BaseClass.Super.OnSubModuleClear_SubModuleBase(self, WaitingList)
  if self.HandleProxy == nil then
    self.TabManager:OnContainerDeActive()
  end
end

function GameSubModuleBase_TabContainerUI:OnUnInitialize_SubModuleBase(MainModuleConfig)
  self.TabManager:OnContainerUnInitialize()
  BaseClass.OnUnInitialize_SubModuleBase(self, MainModuleConfig)
end

function GameSubModuleBase_TabContainerUI:OnTabUnlock_SubModuleBase(tab_content)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabUnlock_SubModuleBase: tab: %s, unlock: %s", tab_content:GetNameForLog(), tostring(tab_content.Unlock))
  self:OnTabUnlock(tab_content)
end

function GameSubModuleBase_TabContainerUI:OnTabEnable_SubModuleBase(tab_content)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabEnable_SubModuleBase: tab: %s, enable: %s", tab_content:GetNameForLog(), tostring(tab_content.Enable))
  self:OnTabEnable(tab_content)
end

function GameSubModuleBase_TabContainerUI:OnTabPreInitialize_SubModuleBase(tab_current, tab_before, waiting_list)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPreInitialize_SubModuleBase: current: %s, before: %s", tab_current:GetNameForLog(), nil ~= tab_before and tab_before:GetNameForLog() or "None")
  self:OnTabPreInitialize(tab_current, tab_before, waiting_list)
end

function GameSubModuleBase_TabContainerUI:OnTabPostInitialize_SubModuleBase(tab_current, tab_before, waiting_list)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPostInitialize_SubModuleBase: current: %s, before: %s", tab_current:GetNameForLog(), nil ~= tab_before and tab_before:GetNameForLog() or "None")
  self:OnTabPostInitialize(tab_current, tab_before, waiting_list)
end

function GameSubModuleBase_TabContainerUI:OnTabPreActive_SubModuleBase(tab_current, tab_before)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPreActive_SubModuleBase: current: %s, before: %s", tab_current:GetNameForLog(), nil ~= tab_before and tab_before:GetNameForLog() or "None")
  self:OnTabPreActive(tab_current, tab_before)
end

function GameSubModuleBase_TabContainerUI:OnTabPostActive_SubModuleBase(tab_current, tab_before)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPostActive_SubModuleBase: current: %s, before: %s", tab_current:GetNameForLog(), nil ~= tab_before and tab_before:GetNameForLog() or "None")
  self:OnTabPostActive(tab_current, tab_before)
end

function GameSubModuleBase_TabContainerUI:OnTabActiveFinish_SubModuleBase(tab_content)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabActiveFinish_SubModuleBase: %s", tab_content:GetNameForLog())
  self:OnTabActiveFinish(tab_content)
  self.TabManager:OnTabActiveFinish(tab_content.Name)
end

function GameSubModuleBase_TabContainerUI:OnTabPreDeActive_SubModuleBase(tab_current, tab_next)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPreDeActive_SubModuleBase: current: %s, next: %s", tab_current:GetNameForLog(), nil ~= tab_next and tab_next:GetNameForLog() or "None")
  self:OnTabPreDeActive(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabPostDeActive_SubModuleBase(tab_current, tab_next)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPostDeActive_SubModuleBase: current: %s, next: %s", tab_current:GetNameForLog(), nil ~= tab_next and tab_next:GetNameForLog() or "None")
  self:OnTabPostDeActive(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabDeActiveFinish_SubModuleBase(tab_content)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabDeActiveFinish_SubModuleBase: %s", tab_content:GetNameForLog())
  self:OnTabDeActiveFinish(tab_content)
  self.TabManager:OnTabDeActiveFinish(tab_content.Name)
end

function GameSubModuleBase_TabContainerUI:OnTabPreUnInitialize_SubModuleBase(tab_current, tab_next)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPreUnInitialize_SubModuleBase: current: %s, next: %s", tab_current:GetNameForLog(), nil ~= tab_next and tab_next:GetNameForLog() or "None")
  self:OnTabPreUnInitialize(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabPostUnInitialize_SubModuleBase(tab_current, tab_next)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabPostUnInitialize_SubModuleBase: current: %s, next: %s", tab_current:GetNameForLog(), nil ~= tab_next and tab_next:GetNameForLog() or "None")
  if nil ~= self.HandleProxy and self.FadeOutAnimationEnd then
    self.HandleProxy:OnSystemFunctionDeActiveFinish()
  end
  self:OnTabPostUnInitialize(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabBlockChange_SubModuleBase(tab_content)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabContainerUI:OnTabBlockChange_SubModuleBase: tab: %s, blocked: %s", tab_content:GetNameForLog(), tostring(tab_content.Blocked))
  self:OnTabBlockChange(tab_content)
end

function GameSubModuleBase_TabContainerUI:OnTabUnlock(tab_content)
end

function GameSubModuleBase_TabContainerUI:OnTabEnable(tab_content)
end

function GameSubModuleBase_TabContainerUI:OnTabPreInitialize(tab_current, tab_before, waiting_list)
end

function GameSubModuleBase_TabContainerUI:OnTabPostInitialize(tab_current, tab_before, waiting_list)
end

function GameSubModuleBase_TabContainerUI:OnTabPreActive(tab_current, tab_before)
end

function GameSubModuleBase_TabContainerUI:OnTabPostActive(tab_current, tab_before)
end

function GameSubModuleBase_TabContainerUI:OnTabActiveFinish(tab_content)
end

function GameSubModuleBase_TabContainerUI:OnTabPreDeActive(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabPostDeActive(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabDeActiveFinish(tab_content)
end

function GameSubModuleBase_TabContainerUI:OnTabPreUnInitialize(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabPostUnInitialize(tab_current, tab_next)
end

function GameSubModuleBase_TabContainerUI:OnTabBlockChange(tab_content)
end

function GameSubModuleBase_TabContainerUI:InitializeSystemFunctionHandle(FunctionHandleParams)
  self.HandleProxy = BaseClass.Super.InitializeSystemFunctionHandle(self, FunctionHandleParams)
  return self.HandleProxy
end

function GameSubModuleBase_TabContainerUI:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  else
    _SP.Logger.LogWarn("GameSubModuleBase_TabContainerUI:TryExitSystem: Handle proxy not found")
  end
end

function GameSubModuleBase_TabContainerUI:OnSystemFunctionActive_SubModuleBase(Params, SystemFunctionType)
  BaseClass.Super.OnSystemFunctionActive_SubModuleBase(self, Params, SystemFunctionType)
  self.TabManager:OnContainerActive()
end

function GameSubModuleBase_TabContainerUI:OnSystemFunctionDeActive_SubModuleBase(Params, SystemFunctionType)
  BaseClass.Super.OnSystemFunctionDeActive_SubModuleBase(self, Params, SystemFunctionType)
  self.TabManager:OnContainerDeActive()
end

function GameSubModuleBase_TabContainerUI:OnControllerFadeOutAnimationEnd(widget_name, controller_id, system_function_type)
  if self.HandleProxy ~= nil and nil ~= self.HandleProxy.FunctionHandleParam and self.HandleProxy.FunctionHandleParam.SystemFunctionType == system_function_type then
    if nil == self.TabManager:GetCurrentTab() then
      self.HandleProxy:OnSystemFunctionDeActiveFinish()
    else
      self.FadeOutAnimationEnd = true
    end
  else
    BaseClass.OnControllerFadeOutAnimationEnd(self, widget_name, controller_id, system_function_type)
  end
end

return GameSubModuleBase_TabContainerUI
