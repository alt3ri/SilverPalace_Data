local s_PT_PT_PuzzleTestSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_PT_PT_PuzzleTestSystem:OnConstruct()
  _SP.Logger.Log(string.format("s_PT_PT_PuzzleTestSystem:OnConstruct"))
  self.PuzzleSystem = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  local PuzzleTestDebugTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PuzzleTestDebugTable)
  if nil ~= PuzzleTestDebugTable and nil ~= PuzzleTestDebugTable[1] then
    self.TargetPuzzleID = PuzzleTestDebugTable[1].PuzzleID
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  if self.WorldRegionSystemUE then
    self.WorldRegionSystemUE:SetIsCustomSceneFloor(true)
  end
end

function s_PT_PT_PuzzleTestSystem:OnInitialize()
  if self.PuzzleSystem ~= nil and nil ~= self.TargetPuzzleID then
    self.PuzzleSystem:Debug_PreparePuzzle(self.TargetPuzzleID)
  end
end

function s_PT_PT_PuzzleTestSystem:OnActive(WaitingList)
  self.StartTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.StartTimer:Bind(self, self.OnStartTimer)
  self.StartTimer:Start(false, 3.0)
end

function s_PT_PT_PuzzleTestSystem:OnCoreTick(DeltaTime)
  if self.StartTimer ~= nil then
    self.StartTimer:TickEvent(DeltaTime)
  end
end

function s_PT_PT_PuzzleTestSystem:OnStartTimer()
  if self.PuzzleSystem ~= nil and nil ~= self.TargetPuzzleID then
    self.PuzzleSystem:Debug_StartPuzzle(self.TargetPuzzleID)
  end
end

function s_PT_PT_PuzzleTestSystem:OnUnInitialize()
end

return s_PT_PT_PuzzleTestSystem
