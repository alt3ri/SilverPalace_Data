local s_CSM_PUI_PuzzleCountdown = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PUI_PuzzleCountdown:OnConstruct(waitingList)
end

function s_CSM_PUI_PuzzleCountdown:OnInitialize(waitingList)
  self.bIsShowCountdown = false
  self:InitCountdownController()
  self.PuzzleModule = self:GetOtherSubModule("PuzzleModule")
  if self.PuzzleModule then
    self.OnCountdownUIShowHandle = self.PuzzleModule:RegisterRefreshCountdownUIEvent(self, self.OnCountdownUIShow)
  end
end

function s_CSM_PUI_PuzzleCountdown:OnUnInitialize()
  if self.PuzzleModule then
    self.PuzzleModule:UnregisterRefreshCountdownUIEvent(self.OnCountdownUIShowHandle)
  end
  self:UnInitCountdownController()
end

function s_CSM_PUI_PuzzleCountdown:OnActive()
end

function s_CSM_PUI_PuzzleCountdown:OnClear(waitingList)
end

function s_CSM_PUI_PuzzleCountdown:OnCountdownUIShow(bIsShow)
  if bIsShow == self.bIsShowCountdown then
    return
  else
    self.bIsShowCountdown = bIsShow
  end
  _SP.Logger.Log("s_CSM_PUI_PuzzleCountdown:OnCountdownUIShow Countdown", bIsShow)
  if bIsShow then
    if self.CountDownController and self.PuzzleModule then
      local CurCountdownTime = self.PuzzleModule:GetPuzzleCountdown() or 0
      self.CountDownController:Activate()
      self.CountDownController:SetTime(CurCountdownTime)
    end
  elseif self.CountDownController then
    self.CountDownController:DeActivate()
  end
end

function s_CSM_PUI_PuzzleCountdown:OnCoreTick()
  if self.bIsShowCountdown and self.PuzzleModule and self.CountDownController then
    local CurCountdownTime = self.PuzzleModule:GetPuzzleCountdown() or 0
    self.CountDownController:SetTime(CurCountdownTime)
  end
end

function s_CSM_PUI_PuzzleCountdown:InitCountdownController()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.CountDownController = CommonUISubModule:GetCountdownController("s_CSM_PUI_PuzzleCountdown", 10)
  end
end

function s_CSM_PUI_PuzzleCountdown:UnInitCountdownController()
  if self.CountDownController then
    self.CountDownController:Release()
    self.CountDownController = nil
  end
end

return s_CSM_PUI_PuzzleCountdown
