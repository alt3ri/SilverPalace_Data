local s_WP_WPGUI_WantedPosterGemUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPGUI_WantedPosterGemUI:OnConstruct(waitingList)
  self.bIsFinished = false
  self.DeActiveParams = nil
end

function s_WP_WPGUI_WantedPosterGemUI:OnInitialize(waitingList)
  self.GemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if self.GemModule then
    self.OnReceivedGemEvolutionResultHandle = self.GemModule:RegisterGemEvolveResultDataDelegate(self, self.OnReceivedGemEvolutionResult)
    self.OnReceivedGemMergeResultHandle = self.GemModule:RegisterGemMergeResultDataDelegate(self, self.OnReceivedGemMergeResult)
  end
  self.CurActiveGemUIType = self.SubModuleConfig.GemUIType.GemEvolution
  self.GemMerge_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_GemMerge")
  self.GemEvolution_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WP_GemEvolution")
end

function s_WP_WPGUI_WantedPosterGemUI:OnUnInitialize()
  if self.GemModule then
    self.GemModule:UnRegisterGemEvolveResultDataDelegate(self.OnReceivedGemEvolutionResultHandle)
    self.GemModule:UnRegisterGemMergeResultDataDelegate(self.OnReceivedGemMergeResultHandle)
    self.OnReceivedGemEvolutionResultHandle = nil
    self.OnReceivedGemMergeResultHandle = nil
  end
end

function s_WP_WPGUI_WantedPosterGemUI:OnActive()
end

function s_WP_WPGUI_WantedPosterGemUI:OnClear(waitingList)
end

function s_WP_WPGUI_WantedPosterGemUI:OpenGemUI(GemUIType, ...)
  self.ViewModel:CloseWidget("UMG_WP_GemMerge")
  self.ViewModel:CloseWidget("UMG_WP_GemEvolution")
  if "GemEvolution" == GemUIType then
    self.CurActiveGemUIType = self.SubModuleConfig.GemUIType.GemEvolution
    self:OpenGemEvolutionUI(...)
  elseif "GemMerge" == GemUIType then
    self.CurActiveGemUIType = self.SubModuleConfig.GemUIType.GemMerge
    self:OpenGemMergeUI(...)
  end
end

function s_WP_WPGUI_WantedPosterGemUI:OpenGemMergeUI(InMergeData)
  self.DeActiveParams = InMergeData
  self.GemMerge_Lua:Open(InMergeData)
end

function s_WP_WPGUI_WantedPosterGemUI:OpenGemEvolutionUI(InEvolutionData)
  self.DeActiveParams = InEvolutionData
  self.GemEvolution_Lua:Open(InEvolutionData)
end

function s_WP_WPGUI_WantedPosterGemUI:Request_GemEvolutionTarget(SourceGemID)
  if self.GemModule then
    _SP.Logger.Log("s_WP_WPGUI_WantedPosterGemUI:Request_GemEvolutionTarget \229\188\128\229\167\139\231\148\179\232\175\183\232\191\155\229\140\150\233\128\137\230\139\169 \233\128\137\230\139\169ID:" .. tostring(SourceGemID))
    self.GemModule:Confirm_GemEvolution_SelectEvt(SourceGemID)
  end
end

function s_WP_WPGUI_WantedPosterGemUI:Request_GemMergeTarget(TargetGemID)
  if self.GemModule then
    _SP.Logger.Log("s_WP_WPGUI_WantedPosterGemUI:Request_GemMergeTarget \229\188\128\229\167\139\231\148\179\232\175\183\229\144\136\230\136\144\233\128\137\230\139\169 \233\128\137\230\139\169ID:" .. tostring(TargetGemID))
    self.GemModule:Confirm_GemMerge_SelectEvt(TargetGemID)
  end
end

function s_WP_WPGUI_WantedPosterGemUI:OnReceivedGemMergeResult(InMergeData)
  _SP.Logger.Log("s_WP_WPGUI_WantedPosterGemUI:OnReceivedGemMergeResult \230\142\165\230\148\182\229\136\176\229\144\136\230\136\144\231\187\147\230\158\156")
  self.bIsFinished = InMergeData.is_finish
  local SlotLevel
  if InMergeData.target_gem_info and InMergeData.target_gem_info.triggered_bonus then
    SlotLevel = InMergeData.target_gem_info.bonus_level
  end
  self.GemMerge_Lua:OnReceivedResult(SlotLevel)
end

function s_WP_WPGUI_WantedPosterGemUI:OnReceivedGemEvolutionResult(InEvolutionData)
  _SP.Logger.Log("s_WP_WPGUI_WantedPosterGemUI:OnReceivedGemEvolutionResult \230\142\165\230\148\182\229\136\176\232\191\155\229\140\150\231\187\147\230\158\156")
  self.bIsFinished = InEvolutionData.is_finish
  local SlotLevel
  if InEvolutionData.target_gem_info and InEvolutionData.target_gem_info.triggered_bonus then
    SlotLevel = InEvolutionData.target_gem_info.bonus_level
  end
  self.GemEvolution_Lua:OnReceivedResult(SlotLevel)
end

function s_WP_WPGUI_WantedPosterGemUI:OnDelayEventEnd()
  self.ParentSubModule:OnEventEnd(self.bIsFinished)
end

function s_WP_WPGUI_WantedPosterGemUI:GetSystemDeActiveParams()
  return self.DeActiveParams
end

function s_WP_WPGUI_WantedPosterGemUI:OnConfirmButtonClicked()
  if self.CurActiveGemUIType == self.SubModuleConfig.GemUIType.GemEvolution then
    local DataID = self.GemEvolution_Lua:GetCurSelectDataID()
    if DataID then
      self:Request_GemEvolutionTarget(DataID)
    end
  elseif self.CurActiveGemUIType == self.SubModuleConfig.GemUIType.GemMerge then
    local DataID = self.GemMerge_Lua:GetCurSelectDataID()
    if DataID then
      self:Request_GemMergeTarget(DataID)
    end
  end
end

return s_WP_WPGUI_WantedPosterGemUI
