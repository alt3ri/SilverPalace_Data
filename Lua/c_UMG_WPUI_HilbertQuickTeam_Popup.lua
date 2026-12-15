local c_UMG_WPUI_HilbertQuickTeam_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local json = require("Util/Json/dkjson")

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:InitData()
  self:InitEvent()
  self:ResetRecommendTeamInfo()
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:InitData()
  self.TeamSystem = self.ParentSubModule.SubSystems.WantedPosterTeamRecommendUISystem
  self.TeamUniFallViewBindings = {}
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:InitEvent()
  self.TeamListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryInitialized, self, self.OnEntryTeamInitialized)
  self.TeamListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryReleased, self, self.OnEntryTeamReleased)
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnUnInitialize()
  self:UnRegisterListDelegate()
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:UnRegisterListDelegate()
  if self.TeamListHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TeamListHandle)
    self.TeamListHandle = nil
  end
  if self.TeamListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TeamListReleasedHandle)
    self.TeamListReleasedHandle = nil
  end
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnShow()
  self.RefreshTeamHandle = self.TeamSystem.OnEventRefreshTeam:Register(self, self.OnTeamDataChange)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1910000233)
  local CurSelectedLevelID = self.TeamSystem:GetCurSelectLevelId()
  local CurSelectedLevelEntry = self.TeamSystem:GetWantedPosterEntryTable(CurSelectedLevelID)
  self.TeamRecommendInfoList = {}
  if CurSelectedLevelEntry then
    self.TeamRecommendInfoList = self.TeamSystem:GetTeamRecommendInfoListByGroup(CurSelectedLevelEntry.TeamRecommendGroup)
  end
  self:InitTeamRecommondList()
  self:ActiveFunctionalTrack_ShowUI()
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnHidden()
  if self.RefreshTeamHandle then
    self.TeamSystem.OnEventRefreshTeam:UnRegister(self.RefreshTeamHandle)
  end
  for k, v in pairs(self.TeamUniFallViewBindings or {}) do
    if v and v > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
  end
  self.TeamUniFallViewBindings = {}
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if not self.TeamSystem then
    return
  end
  self.TeamSystem:CloseRecommendFrame()
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:InitTeamRecommondList()
  self.WidgetBP.UniFallView_List:BP_SetListItems(#self.TeamRecommendInfoList)
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnEntryTeamInitialized(DelegateID, Index, Widget)
  local TeamIndex = Index + 1
  local TeamInfo = self.TeamRecommendInfoList[TeamIndex]
  if not TeamInfo then
    return
  end
  Widget.RichText_Number:SetText(TeamIndex)
  if TeamInfo.Tips and TeamInfo.Tips > 0 then
    Widget.RichText_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TeamInfo.Tips))
    Widget.RichText_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.RichText_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local bIsMainCharacterUnlock = self.TeamSystem:IsCharacterUnlock(TeamInfo.Main)
  local BtnShowText = bIsMainCharacterUnlock and _SP.MultiLanguageManager:GetLanguageTransData(1910000234) or _SP.MultiLanguageManager:GetLanguageTransData(1910000235)
  Widget.CommonBtnSecondary_Dark.Text_Info:SetText(BtnShowText)
  Widget.CommonBtnSecondary_Dark:WBPSetDisable(not bIsMainCharacterUnlock)
  _SP.UIManager:SetNavigationContextId(Widget.CommonBtnSecondary_Dark, 2, false)
  if TeamInfo.Main and TeamInfo.Main > 0 then
    local CharacterID = self.TeamSystem:FormatLeaderCharacterID(TeamInfo.Main)
    _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(CharacterID, self, self.OnLoadMaterialIcon, Widget.UMG_WPUI_HilbertQuickTeamMain_Head.Icon_Head, bIsMainCharacterUnlock)
    Widget.UMG_WPUI_HilbertQuickTeamMain_Head:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.UMG_WPUI_HilbertQuickTeamMain_Head:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  for i = 1, 3 do
    local IconWidget = Widget["UMG_WPUI_HilbertQuickTeam_Head" .. i]
    if IconWidget then
      IconWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      if TeamInfo.Assist and TeamInfo.Assist[i] and TeamInfo.Assist[i] > 0 then
        local CharacterID = self.TeamSystem:FormatLeaderCharacterID(TeamInfo.Assist[i])
        local bIsAssistCharacterUnlock = self.TeamSystem:IsCharacterUnlock(TeamInfo.Assist[i])
        _SP.UIManager.UIIconManager:LoadCharacterHeadIcon(CharacterID, self, self.OnLoadMaterialIcon, IconWidget.Icon_Head, bIsAssistCharacterUnlock)
        IconWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
  if self.TeamUniFallViewBindings and self.TeamUniFallViewBindings[TeamIndex] and self.TeamUniFallViewBindings[TeamIndex] > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUniFallViewBindings[TeamIndex])
    self.TeamUniFallViewBindings[TeamIndex] = nil
  end
  self.TeamUniFallViewBindings[TeamIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.CommonBtnSecondary_Dark.Btn_ClickArea.OnClicked, self, self.OnClickedTeam, TeamIndex)
  Widget.Focus:WBPSetFocusState(false)
  Widget.CommonBtnSecondary_Dark.Key_Console.Txt_Key:SetText("<img id=\"Gamepad_FaceButton_Bottom\"/>")
  Widget.Text_Hint:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000311))
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnEntryTeamReleased(DelegateID, Index, Widget)
  local TeamIndex = Index + 1
  if self.TeamUniFallViewBindings and self.TeamUniFallViewBindings[TeamIndex] and self.TeamUniFallViewBindings[TeamIndex] > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TeamUniFallViewBindings[TeamIndex])
    self.TeamUniFallViewBindings[TeamIndex] = nil
  end
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnLoadMaterialIcon(Texture, ImgWidget, bIsCharacterUnlock)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue("BaseTexture", Texture)
  ImgWidgetM:SetScalarParameterValue("Desaturation", bIsCharacterUnlock and 0 or 1)
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnClickedTeam(DelegateID, ItemIndex)
  local TeamInfo = self.TeamRecommendInfoList[ItemIndex]
  if not TeamInfo then
    return
  end
  local bIsMainCharacterUnlock = self.TeamSystem:IsCharacterUnlock(TeamInfo.Main)
  if not bIsMainCharacterUnlock then
    local popup_module = self:GetOtherSubModule("Popup")
    if popup_module then
      popup_module:ShowToastWidgetByID(1910000243)
    end
    return
  end
  local TeamData = self.TeamSystem:MakeTeamDataByRecommendId(TeamInfo.ID)
  if not TeamData or #TeamData <= 0 then
    return
  end
  self.bWaitServerSaveTeamData = true
  self.TeamSystem:SaveRecommendTeamData(TeamData)
  self:SetUnownerCharacterID(TeamInfo)
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:OnTeamDataChange()
  if not self.bWaitServerSaveTeamData then
    return
  end
  self.bWaitServerSaveTeamData = false
  self:ActiveFunctionalTrack_UseTeam()
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  local popup_module = self:GetOtherSubModule("Popup")
  if popup_module then
    popup_module:ShowToastWidgetByID(1910000242)
  end
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:ActiveFunctionalTrack_UseTeam()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local config = _SP.TrackSystem.Config
  local unowner_str = ""
  for _, v in pairs(self.recommend_team_info.unowner_character_id) do
    unowner_str = unowner_str .. tostring(v) .. ","
  end
  event_data.unowned_character_id = unowner_str
  event_data.team_id = self.recommend_team_info.team_id
  event_data.result = self.recommend_team_info.result or 1
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.WantedPoster, config.SubCategoryType.WantedPoster, event_data)
  self:ResetRecommendTeamInfo()
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:SetUnownerCharacterID(TeamInfo)
  self:ResetRecommendTeamInfo()
  self.recommend_team_info.team_id = TeamInfo.ID
  self.recommend_team_info.unowner_character_id = self:GetUnlockCharacterID(TeamInfo)
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:ResetRecommendTeamInfo()
  self.recommend_team_info = {
    team_id = 0,
    unowner_character_id = {},
    result = 1
  }
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:ActiveFunctionalTrack_ShowUI()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local config = _SP.TrackSystem.Config
  local recommend_team_info = {}
  for _, Data in pairs(self.TeamRecommendInfoList) do
    local teamInfo = {
      team_id = 0,
      unowner_character_id = {}
    }
    teamInfo.team_id = Data.ID
    teamInfo.unowner_character_id = self:GetUnlockCharacterID(Data)
    recommend_team_info[#recommend_team_info + 1] = teamInfo
  end
  event_data.recommend_team_info = json.encode(recommend_team_info)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.WantedPoster, config.SubCategoryType.WantedPoster, event_data)
end

function c_UMG_WPUI_HilbertQuickTeam_Popup:GetUnlockCharacterID(TeamInfo)
  local unlock_character_id = {}
  if TeamInfo.Main and not self.TeamSystem:IsCharacterUnlock(TeamInfo.Main) then
    table.insert(unlock_character_id, TeamInfo.Main)
  end
  for i = 1, #TeamInfo.Assist do
    if not self.TeamSystem:IsCharacterUnlock(TeamInfo.Assist[i]) then
      table.insert(unlock_character_id, TeamInfo.Assist[i])
    end
  end
  return unlock_character_id
end

return c_UMG_WPUI_HilbertQuickTeam_Popup
