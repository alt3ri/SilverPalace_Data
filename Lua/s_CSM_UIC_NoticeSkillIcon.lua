local s_CSM_UIC_NoticeSkillIcon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_NoticeSkillIcon:OnConstruct(waitingList)
end

function s_CSM_UIC_NoticeSkillIcon:OnInitialize(waitingList)
  self.NoticeSkillIconProxyHandle = self.ParentSubModule:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon,
    WidgetName = "UMG_Skills_MouseKey"
  })
  self.NoticeSkillIcon_Controller = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_Skills_MouseKey")
  self.GameSettingSubModule = self.ParentSubModule:GetOtherSubModule("GameSettingSubModule")
end

function s_CSM_UIC_NoticeSkillIcon:OnInitializeNetworkData(waitingList)
end

function s_CSM_UIC_NoticeSkillIcon:OnActive()
end

function s_CSM_UIC_NoticeSkillIcon:OnClear(waitingList)
end

function s_CSM_UIC_NoticeSkillIcon:OnUnInitialize()
end

function s_CSM_UIC_NoticeSkillIcon:GetRichTextByFkey(Key)
  local Parts = {}
  if "None" ~= Key then
    Parts[#Parts + 1] = "<img id=\""
    Parts[#Parts + 1] = Key .. "\""
    Parts[#Parts + 1] = "/>"
  end
  local Ret = ""
  Ret = table.concat(Parts)
  return Ret
end

function s_CSM_UIC_NoticeSkillIcon:UpdateEnergyInfoByTick(CharacterInfo)
  local SkillIConID, bActive, bNeedPress = CharacterInfo:GetResourceJudgmentInfo_CPP()
  if self.SkillIConID ~= SkillIConID or self.bNeedPress ~= bNeedPress or self.bInputDeviceChanged then
    if self.bInputDeviceChanged then
      self.bInputDeviceChanged = false
    end
    self.SkillIConID = SkillIConID
    self.bNeedPress = bNeedPress
    if self.GameSettingSubModule then
      local KeyStr = self.GameSettingSubModule:GetPlayerMappingCurrentKeyFromLogicKeyName(SkillIConID)
      local IconStr = self:GetRichTextByFkey(KeyStr)
      if self.NoticeSkillIcon_Controller then
        self.NoticeSkillIcon_Controller:SetSkillIconStr(IconStr, bNeedPress)
      end
    end
  end
  if self.SkillIconActive ~= bActive then
    if self.NoticeSkillIcon_Controller then
      self.NoticeSkillIcon_Controller:SetSkillIconActive(bActive)
    end
    self.SkillIconActive = bActive
  end
end

function s_CSM_UIC_NoticeSkillIcon:OnInputDeviceChanged(DeviceType)
  self.DeviceType = DeviceType
  self.bInputDeviceChanged = true
end

return s_CSM_UIC_NoticeSkillIcon
