local s_CSM_IGCTUI_InGameCharacterTrialUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnConstruct(waitingList)
  self._HandleProxy = nil
  self.SwitcherHandle = nil
  self.IconPrefixPath = nil
  self.CharacterTrailUIInfo = nil
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnInitialize(waitingList)
  self._HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterTrialUI
  })
  local CharacterTrialConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrialConfig)
  if not CharacterTrialConfig then
    _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:OnInitialize() C_CharacterTrialConfig is nil, ID:1")
    return
  end
  self.IconPrefixPath = CharacterTrialConfig.DefaultPath
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnActive()
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnClear(waitingList)
  self.SwitcherHandle = nil
  self.CharacterTrailUIInfo = nil
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnUnInitialize()
  self._HandleProxy = nil
  self.SwitcherHandle = nil
  self.CharacterTrailUIInfo = nil
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.SwitcherHandle = Params.SwitcherHandle
  if not self.ViewModel then
    _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:OnSystemFunctionActive() ViewModel is nil")
    return
  end
  local WidgetController = self.ViewModel:GetWidgetLuaObject("UMG_Activity_UpCharacterTrial_Details_Popup")
  if not WidgetController then
    _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:OnSystemFunctionActive() WidgetController is nil")
    return
  end
  local ActiveParams = Params.ActiveParams
  local CharacterTrialUI = ActiveParams and ActiveParams.CharacterTrialUI
  local CharacterTrailInfo = CharacterTrialUI and CharacterTrialUI.CharacterTrailInfo
  if not self:BuildCharacterTrailInfo(CharacterTrailInfo) then
    _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:OnSystemFunctionActive() BuildCharacterTrailInfo failed")
    return
  end
  WidgetController:SetCharacterUIData(self.CharacterTrailUIInfo)
  self:OpenDetailsPopup()
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OpenDetailsPopup()
  if not self.ViewModel or not self.CharacterTrailUIInfo then
    return
  end
  self.ViewModel:OpenWidget("UMG_Activity_UpCharacterTrial_Details_Popup")
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.ViewModel then
    self.ViewModel:CloseWidget("UMG_Activity_UpCharacterTrial_Details_Popup")
  end
  self.CharacterTrailUIInfo = nil
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:BuildCharacterTrailInfo(CharacterTrailInfo)
  self.CharacterTrailUIInfo = nil
  if not CharacterTrailInfo then
    _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:BuildCharacterTrailInfo() CharacterTrailInfo is nil")
    return false
  end
  local CharacterImgOffset = CharacterTrailInfo.CharacterImgOffset
  local PortraitOffset
  if type(CharacterImgOffset) == "table" then
    PortraitOffset = {
      X = tonumber(CharacterImgOffset[1]) or 0,
      Y = tonumber(CharacterImgOffset[2]) or 0
    }
  end
  local CharacterTrailUIInfo = {
    CharacterID = CharacterTrailInfo.CharacterID,
    PortraitOffset = PortraitOffset,
    PageList = {}
  }
  local SourcePageList = CharacterTrailInfo.PageList or {}
  for _, PageData in pairs(SourcePageList) do
    local PageInfo = {
      PageTitle = PageData.PageTitle,
      ContentInfo = {}
    }
    local ContentList = PageData.ContentList or {}
    for i, ContentID in ipairs(ContentList) do
      local ContentConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterTrialContent, ContentID)
      if not ContentConfig then
        _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:BuildCharacterTrailInfo() C_CharacterTrialContent is nil, ID:" .. tostring(ContentID))
        return false
      end
      local Sections = ContentConfig.Sections
      if not Sections or 0 == #Sections then
        _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:BuildCharacterTrailInfo() ContentConfig.Sections is empty, ContentID:" .. tostring(ContentID))
        return false
      end
      local SectionList = {}
      for j, SectionID in ipairs(Sections) do
        local SectionConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterTrialSection, SectionID)
        if not SectionConfig then
          _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:BuildCharacterTrailInfo() C_CharacterTrialSection is nil, ID:" .. tostring(SectionID))
          return false
        end
        SectionList[j] = {
          Type = SectionConfig.Type,
          Param_PC = SectionConfig.Param_PC,
          Param_Gamepad = SectionConfig.Param_Gamepad,
          Param_Mobile = SectionConfig.Param_Mobile
        }
      end
      PageInfo.ContentInfo[i] = {
        ChildTitle = ContentConfig.Title,
        Sections = SectionList
      }
    end
    CharacterTrailUIInfo.PageList[PageData.PageIndex] = PageInfo
  end
  self.CharacterTrailUIInfo = CharacterTrailUIInfo
  return true
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:BuildIconPath(IconAssertName)
  if not self.IconPrefixPath or not IconAssertName then
    _SP.Logger.LogWarn("s_CSM_IGCTUI_InGameCharacterTrialUI:BuildIconPath() IconPrefixPath or IconAssertName is nil")
    return nil
  end
  return self.IconPrefixPath .. IconAssertName .. "." .. IconAssertName
end

function s_CSM_IGCTUI_InGameCharacterTrialUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

return s_CSM_IGCTUI_InGameCharacterTrialUI
