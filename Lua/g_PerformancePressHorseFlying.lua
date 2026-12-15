local PerformancePressHorseFlying = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local PressHorseFlyingCore = require("Global/GlobalSystem/PerformanceCollection/PerformancePressHorseFlyingCore")

function PerformancePressHorseFlying:OnInitialize()
end

function PerformancePressHorseFlying:OnUnInitialize()
  if self.CoreTickerHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickerHandle)
  end
end

function PerformancePressHorseFlying:OnTick(DeltaTime)
  PressHorseFlyingCore:Run(DeltaTime)
end

function PerformancePressHorseFlying:StartRuning(config)
  if self.CoreTickerHandle == nil then
    self.CoreTickerHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_Global(self, self.OnTick)
  end
  PressHorseFlyingCore:Start(config)
end

function PerformancePressHorseFlying:StopRuning()
  if self.CoreTickerHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_Global(self.CoreTickerHandle)
  end
  PressHorseFlyingCore:Stop()
end

return PerformancePressHorseFlying
