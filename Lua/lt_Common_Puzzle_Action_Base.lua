local lt_Common_Puzzle_Action_Base = {}

function lt_Common_Puzzle_Action_Base:OnConstruct_Base(PuzzleInstance, PuzzleObject, ...)
  self.PuzzleInstance = PuzzleInstance
  self.PuzzleObject = PuzzleObject
  self:OnConstruct(self.PuzzleInstance, self.PuzzleObject, ...)
end

function lt_Common_Puzzle_Action_Base:OnConstruct(PuzzleInstance, PuzzleObject, ActionData, ...)
end

function lt_Common_Puzzle_Action_Base:Execute()
end

function lt_Common_Puzzle_Action_Base:OnDestroy()
end

function lt_Common_Puzzle_Action_Base:GetPuzzleObject()
  return self.PuzzleObject
end

function lt_Common_Puzzle_Action_Base:GetHandle()
  if self.PuzzleObject == nil then
    return nil
  end
  return self.PuzzleObject:GetHandle()
end

function lt_Common_Puzzle_Action_Base:RequireHandle(Operation)
  return self:GetHandle()
end

return lt_Common_Puzzle_Action_Base
