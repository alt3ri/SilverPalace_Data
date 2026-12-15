local s_SP_S_Play = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_SP_S_Play:OnConstruct()
  _SP.Logger.Log("============>s_SP_S_Play:OnConstruct")
  self.SwitchLevelEventHandle = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_SP_S_Play:OnInitialize()
  local NoonTimePeriod = 2
  local SunyWeather = 1
  self.ParentSubModule:GetOtherSubModule("TODModule"):SetTOD(NoonTimePeriod, SunyWeather)
end

function s_SP_S_Play:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  local SwitchState = UE.ESPGameMainLevelSwitchState
  if ArriveState == SwitchState.AfterHideLoading then
  end
end

function s_SP_S_Play:OnPreview()
  self.ScenarioSystem = self.ParentSubModule.MainModule.SubModules.ScenarioModule.SubSystems.ScenarioSys
  local PlayInstanceID = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ScenarioDebugConfig, "PlayInstanceID")
  PlayInstanceID = math.tointeger(tonumber(PlayInstanceID))
  self.ScenarioSystem:Preview(PlayInstanceID, _SP.BaseType.FVector:new(350, 60, 0), _SP.BaseType.FRotator:new(0, 0, 90))
end

function s_SP_S_Play:OnCoreTick(DeltaTime)
  if self.Timer then
    self.Timer:TickEvent(DeltaTime)
  end
  if self.Timer1 then
    self.Timer1:TickEvent(DeltaTime)
  end
end

function s_SP_S_Play:OnPlayNode1()
  _SP.Logger.Log("============>~~~~~~1 fadeout")
end

function s_SP_S_Play:OnPlayNode2()
  _SP.Logger.Log("============>~~~~~~2")
end

function s_SP_S_Play:TestSequence()
  self.ScenarioSystem:OnSequenceMark("mark")
end

function s_SP_S_Play:OnUnInitialize()
  _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.SwitchLevelEventHandle)
end

return s_SP_S_Play
