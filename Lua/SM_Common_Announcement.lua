local SM_Common_Announcement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Announcement.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Announcement/SMC_Common_Announcement"):New()
SM_Common_Announcement.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Announcement/SL_Common_Announcement"):New()

function SM_Common_Announcement:OnConstruct(MainModuleConfig)
end

function SM_Common_Announcement:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "Announcement")
  local MainModuleType = self.MainModule:GetModuleType()
  if MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 then
  else
    self:InitSystemFunctionControllerHandle()
  end
end

function SM_Common_Announcement:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
  self:UnInitSystemFunctionControllerHandle()
end

function SM_Common_Announcement:InitSystemFunctionControllerHandle()
  self.SystemFunctionControllerHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.Announcement)
  if not self.SystemFunctionControllerHandle then
    return
  end
  local FunctionMap = {
    RegisterOnSystemFunctionActive = "OnSystemActive",
    RegisterOnSystemFunctionDeActive = "OnSystemDeActive"
  }
  for RegisterFunction, Event in pairs(FunctionMap) do
    if self.SystemFunctionControllerHandle[RegisterFunction] and self[Event] then
      self.SystemFunctionControllerHandle[RegisterFunction](self.SystemFunctionControllerHandle, self, self[Event])
    end
  end
end

function SM_Common_Announcement:UnInitSystemFunctionControllerHandle()
  if self.SystemFunctionControllerHandle then
    self.SystemFunctionControllerHandle:UnRegisterAll()
  end
end

function SM_Common_Announcement:Exit()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_Announcement:OnSystemActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  if Params.ActiveParams.Normal then
    self:OpenAnnouncePanel()
  end
  if Params.ActiveParams.SystemJump then
    self:OpenAnnouncePanel()
  end
end

function SM_Common_Announcement:OnSystemDeActive(Params)
  self:GetViewModel():CloseWidget("UMG_BulletinBoard_Main")
end

function SM_Common_Announcement:OpenAnnouncePanel()
  self:GetSubModuleSystem("BoardSystem"):OpenAnnouncePanel()
end

function SM_Common_Announcement:CloseAnnouncePanel()
  self:GetViewModel():CloseWidget("UMG_BulletinBoard_Main")
end

return SM_Common_Announcement
