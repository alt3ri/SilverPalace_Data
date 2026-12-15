local PerformanceAutomationHorseFlying = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local HorseFlyingCore = require("Global/GlobalSystem/PerformanceCollection/PerformanceHorseFlyingCore")

function PerformanceAutomationHorseFlying:OnInitialize()
end

function PerformanceAutomationHorseFlying:OnUnInitialize()
  if self.CoreTickerHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickerHandle)
  end
end

function PerformanceAutomationHorseFlying:OnTick(DeltaTime)
  HorseFlyingCore:Run(DeltaTime)
end

function PerformanceAutomationHorseFlying:StartRuning(trace_mode)
  if self.CoreTickerHandle == nil then
    self.CoreTickerHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnTick)
  end
  if nil == trace_mode then
    trace_mode = "llm"
  end
  HorseFlyingCore:Start(trace_mode)
end

function PerformanceAutomationHorseFlying:StopRuning()
  if self.CoreTickerHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickerHandle)
  end
  HorseFlyingCore:Stop()
end

function PerformanceAutomationHorseFlying:SetRunningMode(run_mode)
  HorseFlyingCore:RunningMode(run_mode)
end

return PerformanceAutomationHorseFlying
