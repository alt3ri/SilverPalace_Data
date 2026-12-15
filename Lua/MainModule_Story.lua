local MainModule_Story = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_Story.MainModuleConfig = _SP.MakeClass("Module/MainModule_Story/MainModuleConfig_Story"):New()
MainModule_Story.SubModuleListConfig = _SP.MakeClass("Module/MainModule_Story/SubModuleList_Story"):New()

function MainModule_Story:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_Story:OnInitialize(FromModule, ToModule)
  local WorldRegionModule = self:GetSubModule("WorldRegionModule")
  if WorldRegionModule then
    local CurrentMapID = WorldRegionModule:GetCurrentMapID()
    local MapData = WorldRegionModule:GetMapDataForID(CurrentMapID)
    if MapData and MapData.WorldType > 0 and MapData.WorldType == _SP.DataManager.DataEnumTypeConfig.WorldType.ParallelWorld then
      self.ConfirmAndPauseModule = self:GetSubModule("ConfirmAndPause")
      if self.ConfirmAndPauseModule then
        local PopupDialogParam = {
          PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.Story,
          LuaObject = self,
          PauseButtonCallback = self.PauseButtonCallBack
        }
        self.PauseHandle = self.ConfirmAndPauseModule:SetPauseParam(PopupDialogParam)
      end
    end
  end
  local StoryType = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Story
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.Ride, StoryType)
  _SP.SystemFunctionController:SetSystemFunctionDisable(_SP.SystemFunctionController.Config.SystemFunctionType.PhotoUI, StoryType)
end

function MainModule_Story:OnUnInitialize()
  if self.ConfirmAndPauseModule and self.PauseHandle then
    self.ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
    self.PauseHandle = nil
  end
  self.ConfirmAndPauseModule = nil
end

function MainModule_Story:PauseButtonCallBack(PauseButtonType)
  if PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Continue then
    _SP.Logger.Log("MainModule_Story:PauseButtonCallBack Continue")
  elseif PauseButtonType == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    self:OnQuitStory()
  end
end

function MainModule_Story:OnQuitStory()
  local StoryModule = self:GetSubModule("Story")
  StoryModule:QuitGameplay()
end

function MainModule_Story:GetDefaultInitializeSubModuleGroup()
  return {"CommonUI"}
end

return MainModule_Story
