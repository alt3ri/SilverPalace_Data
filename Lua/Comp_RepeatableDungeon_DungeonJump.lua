local Comp_RepeatableDungeon_DungeonJump = {}

function Comp_RepeatableDungeon_DungeonJump:OnConstruct(DungeonCommonSystem)
  self.DungeonCommonSystem = DungeonCommonSystem
  self:RegistSystemJump()
end

function Comp_RepeatableDungeon_DungeonJump:OnUnInitialize()
  self:UnRegistSystemJump()
end

function Comp_RepeatableDungeon_DungeonJump:RegistSystemJump()
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.DungeonJump)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnDungeonJumpActive)
  end
end

function Comp_RepeatableDungeon_DungeonJump:UnRegistSystemJump()
  if self.Handle ~= nil then
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.DungeonJump)
    self.Handle = nil
  end
end

function Comp_RepeatableDungeon_DungeonJump:OnDungeonJumpActive(Params, SystemFunctionType)
  _SP.Logger.LogFormat("[RepeatableDungeonSystem] Comp_RepeatableDungeon_DungeonJump:OnDungeonJumpActive")
  if Params.ActiveParams.SystemJump ~= nil and nil ~= Params.ActiveParams.SystemJump.IntArgs then
    local DungeonID = Params.ActiveParams.SystemJump.IntArgs[1]
    _SP.Logger.LogFormat("[RepeatableDungeonSystem] Comp_RepeatableDungeon_DungeonJump:OnDungeonJumpActive DungeonID: %d", tostring(DungeonID))
    self.DungeonCommonSystem:ReqEnterDungeon(DungeonID)
  end
end

return Comp_RepeatableDungeon_DungeonJump
