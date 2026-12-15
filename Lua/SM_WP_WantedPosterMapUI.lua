local SM_WP_WantedPosterMapUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterMapUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterMapUI/SMC_WP_WantedPosterMapUI"):New()
SM_WP_WantedPosterMapUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterMapUI/SL_WP_WantedPosterMapUI"):New()

function SM_WP_WantedPosterMapUI:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterMapUI)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
    self.Handle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnload)
  end
end

function SM_WP_WantedPosterMapUI:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self:OpenBigMap()
end

function SM_WP_WantedPosterMapUI:OnSystemFunctionDeActive(Params)
  self:CloseBigMap()
end

function SM_WP_WantedPosterMapUI:GetEventType(EventID)
  local EventConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEventTable, EventID)
  if EventConfig then
    return EventConfig.WantedEventType
  end
  return nil
end

function SM_WP_WantedPosterMapUI:GetEventProcessID(EventID)
  return self.SubSystems.BigMap:GetEventProcessID(EventID)
end

function SM_WP_WantedPosterMapUI:OnSystemFunctionLoad(Params, WaitingList)
  local SystemJump = Params.LoadParams.SystemJump
  if SystemJump then
    local IntArgs = SystemJump.IntArgs
    if IntArgs then
      if WaitingList then
        self.WaitingListHandle = WaitingList:RegisterWaitingList("BigMapJump")
      end
      self.JumpWorldID = IntArgs[1]
      self.JumpTagType = IntArgs[2]
      self.JumpTagID = IntArgs[3]
    end
  end
  self.SubSystems.BigMap.BigMapActive:Broadcast(WaitingList)
end

function SM_WP_WantedPosterMapUI:NeedAutoTickSystem()
  return true
end

function SM_WP_WantedPosterMapUI:OnSystemFunctionUnload(Params)
end

function SM_WP_WantedPosterMapUI:OpenBigMap()
  local ViewModel = self:GetViewModel()
  ViewModel:OpenWidget("UMG_WP_WPRR_Map")
  ViewModel:OpenWidget("UMG_WP_WPRR_MapMessage")
end

function SM_WP_WantedPosterMapUI:CloseBigMap()
  local ViewModel = self:GetViewModel()
  ViewModel:CloseWidget("UMG_WP_WPRR_Map")
  ViewModel:CloseWidget("UMG_WP_WPRR_MapMessage")
end

function SM_WP_WantedPosterMapUI:OnUnInitialize()
end

return SM_WP_WantedPosterMapUI
