local PerformanceAutomationRunMap = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local RunMapCore = require("Global/GlobalSystem/PerformanceCollection/PerformanceAutomationRunMapCore")

function PerformanceAutomationRunMap:OnInitialize()
  if self.CoreTickerHandle == nil then
    self.CoreTickerHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnTick)
  end
end

function PerformanceAutomationRunMap:OnUnInitialize()
  if self.CoreTickerHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickerHandle)
  end
end

function PerformanceAutomationRunMap:OnTick(DeltaTime)
end

function PerformanceAutomationRunMap:StartSwarm(trace_mode)
end

function PerformanceAutomationRunMap:StartCafe(trace_mode)
end

function PerformanceAutomationRunMap:StartPolice(trace_mode)
end

function PerformanceAutomationRunMap:StartAll(trace_mode)
end

function PerformanceAutomationRunMap:StopRuning()
end

return PerformanceAutomationRunMap
