local c_UMG_BattleDynamicUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleDynamicUI_Base:InitializeFromSystem(InDynamicID)
  self.SPQTESystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPQTESystem.StaticClass())
  if self.SPQTESystem == nil then
    return
  end
  local Result = false
  self.InputKeys = {}
  self.SPQTERow = UE.FSPQTERow()
  Result = self.SPQTESystem:GetQTERowByID(InDynamicID, self.SPQTERow)
  if true == Result then
    local ID = self.SPQTERow.ID
    self.InputKeys = self.SPQTERow.InputKeys:ToTable()
    self.bShowTimeLimitUI = self.SPQTERow.bShowTimeLimitUI
    self.TimeLimit = self.SPQTERow.TimeLimit
    self.bShowProgressUI = self.SPQTERow.bShowProgressUI
    self.OverallProgress = self.SPQTERow.OverallProgress
  end
  self.DynamicID = InDynamicID
  self.DynamicUILoader = self.ParentSubModule:GetSubModuleSystem("DynamicUILoader")
  self.InputSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
end

function c_UMG_BattleDynamicUI_Base:OnShow_ControllerBase()
  c_UMG_BattleDynamicUI_Base.Super.OnShow_ControllerBase(self)
  if self._TickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
    self._TickHandle = nil
  end
  self._TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.TickSetTimerProgress)
end

function c_UMG_BattleDynamicUI_Base:TickSetTimerProgress()
  if self.SPQTESystem then
    self.ProgerssPercent = self.SPQTESystem:GetQTEProgress()
    self.TimeValue, self.TimeLimit = self.SPQTESystem:GetQTETime(0, 0)
    self.TimePercent = self.TimeValue / self.TimeLimit
  end
end

function c_UMG_BattleDynamicUI_Base:OnHide_ControllerBase()
  if self._TickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
    self._TickHandle = nil
  end
  c_UMG_BattleDynamicUI_Base.Super.OnHide_ControllerBase(self)
end

return c_UMG_BattleDynamicUI_Base
