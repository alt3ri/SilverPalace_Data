local s_D_CTS_CharacterTrailSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_D_CTS_CharacterTrailSystem:OnConstruct()
  self.ViewPageState = false
end

function s_D_CTS_CharacterTrailSystem:OnInitialize()
  self:InitializeDungeonTrailInfo()
end

function s_D_CTS_CharacterTrailSystem:OnActive()
  if self.CurrentDungeonTrailInfo then
    self:PreloadTrialPortrait()
    self:OpenCharacterTrailUI()
    self:SetQuickKeyEnable(true)
  end
end

function s_D_CTS_CharacterTrailSystem:OnUnInitialize()
  self.CurrentDungeonTrailInfo = nil
  self.ViewPageState = false
  self:SetQuickKeyEnable(false)
end

function s_D_CTS_CharacterTrailSystem:InitializeDungeonTrailInfo()
  self.CurrentDungeonTrailInfo = nil
  local DungeonModule = self:GetOtherSubModule("DungeonModule")
  if not DungeonModule then
    _SP.Logger.LogWarn("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:InitializeDungeonTrailInfo DungeonModule is not found")
    return
  end
  local DungeonID = DungeonModule:GetCurrentDungeonID()
  if not DungeonID then
    _SP.Logger.LogWarn("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:InitializeDungeonTrailInfo DungeonID is not found")
    return
  end
  local C_CharacterTrialPageTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrialPage)
  if not C_CharacterTrialPageTable then
    _SP.Logger.LogWarn("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:InitializeDungeonTrailInfo C_CharacterTrialPageTable is not found")
    return
  end
  local PageIDList = {}
  local CharacterID = 0
  local CharacterImgOffset
  for _, Page in pairs(C_CharacterTrialPageTable) do
    if Page.DungeonID == DungeonID then
      local PageInfo = {
        PageIndex = Page.PageIndex,
        PageTitle = Page.PageTitle,
        ContentList = {}
      }
      PageIDList[Page.ID] = PageInfo
      if 0 == CharacterID then
        CharacterID = Page.CharacterID
      end
      CharacterImgOffset = CharacterImgOffset or _SP.CopyTable(Page.CharacterImgOffset, {})
    end
  end
  if not next(PageIDList) then
    _SP.Logger.LogFormat("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:InitializeDungeonTrailInfo PageIDList is empty, DungeonID:%s, not CharacterTrial Dungeon", tostring(DungeonID))
    return
  end
  local C_CharacterTrialContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterTrialContent)
  if not C_CharacterTrialContentTable then
    _SP.Logger.LogWarn("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:InitializeDungeonTrailInfo C_CharacterTrialContentTable is not found")
    return
  end
  for _, Content in pairs(C_CharacterTrialContentTable) do
    local PageInfo = PageIDList[Content.PageID]
    if PageInfo then
      table.insert(PageInfo.ContentList, Content.ID)
    end
  end
  self.CurrentDungeonTrailInfo = {
    DungeonID = DungeonID,
    CharacterID = CharacterID,
    CharacterImgOffset = CharacterImgOffset,
    PageList = PageIDList
  }
  _SP.Logger.LogFormat("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:InitializeDungeonTrailInfo DungeonID:%s, CharacterID:%s", tostring(DungeonID), tostring(CharacterID))
end

function s_D_CTS_CharacterTrailSystem:PreloadTrialPortrait()
  local TrailInfo = self.CurrentDungeonTrailInfo
  if not TrailInfo then
    return
  end
  _SP.UIManager.UIIconManager:LoadCharacterTrialImg(TrailInfo.CharacterID, self, self.OnPreloadTrialPortrait)
end

function s_D_CTS_CharacterTrailSystem:OnPreloadTrialPortrait(Texture)
end

function s_D_CTS_CharacterTrailSystem:SetQuickKeyEnable(Enable)
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if not InputSystem then
    _SP.Logger.LogWarn("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:SetQuickKeyEnable InputSystem not valid")
    return
  end
  local Action = _SP.DataManager.DataEnumTypeConfig.InputAction.CharacterTrialGuide
  if Enable then
    InputSystem:BindInputStateAndInputActionForOtherSystem(Action, true, self, self.OpenCharacterTrailUI)
  else
    InputSystem:UnBindInputStateAndInputActionForOtherSystem(Action, true, self)
  end
end

function s_D_CTS_CharacterTrailSystem:OpenCharacterTrailUI()
  if not self.CurrentDungeonTrailInfo then
    _SP.Logger.LogWarn("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:OpenCharacterTrailUI CurrentDungeonTrailInfo is nil")
    return
  end
  local SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup("CharacterTrialUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "CharacterTrialUI", {
    CharacterTrailInfo = self.CurrentDungeonTrailInfo
  })
  if not SwitcherHandle then
    _SP.Logger.LogWarn("[CharacterTrailSystem]s_D_CTS_CharacterTrailSystem:OnActive SwitchMutexGroup CharacterTrialUI failed")
    return
  end
end

function s_D_CTS_CharacterTrailSystem:SetViewPageState(ViewPageState)
  self.ViewPageState = ViewPageState
end

function s_D_CTS_CharacterTrailSystem:GetViewPageState()
  return self.ViewPageState
end

return s_D_CTS_CharacterTrailSystem
