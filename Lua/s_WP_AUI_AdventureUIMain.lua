local s_WP_AUI_AdventureUIMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_AUI_AdventureUIMain:OnConstruct(waitingList)
  self.AudioIdTab = {
    14042,
    14292,
    14285,
    14296,
    14293,
    14297
  }
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_WP_AUI_AdventureUIMain:OnInitialize(waitingList)
  self.MainPanel = self.ViewModel:GetWidgetLuaObject("UMG_WP_AdventurePanel_V2")
  self.WP_AdventureSys = self:GetOtherSubModule("Adventure")
  if self.WP_AdventureSys then
    self.EndHandle = self.WP_AdventureSys:RegisterAdventureEndDelegate(self, self.OnAdventureEnd)
    self.NextHandle = self.WP_AdventureSys:RegisterNextAdvContentDelegate(self, self.AddNewContent)
  else
    _SP.Logger.LogWarn("s_WP_AUI_AdventureUIMain: OnInitialize() self.WP_AdventureSys is nil")
  end
end

function s_WP_AUI_AdventureUIMain:OnUnInitialize()
  if self.WP_AdventureSys then
    self.WP_AdventureSys:UnRegisterAdventureEndDelegate(self.EndHandle)
    self.WP_AdventureSys:UnRegisterNextAdvContentDelegate(self.NextHandle)
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_WP_AUI_AdventureUIMain:OnAdventureEnd()
  local WantedPosterUIDispatcherModule = self:GetOtherSubModule("WantedPosterUIDispatcher")
  if WantedPosterUIDispatcherModule then
    WantedPosterUIDispatcherModule:TrySettlement()
  end
  self.ParentSubModule:ExitSystem()
end

function s_WP_AUI_AdventureUIMain:OnInitializeNetworkData(waitingList)
end

function s_WP_AUI_AdventureUIMain:OnActive()
end

function s_WP_AUI_AdventureUIMain:OnClear(waitingList)
end

function s_WP_AUI_AdventureUIMain:GeneratedDialogList()
  local _, readLastID = self.WP_AdventureSys:GetCurAdvFirstAndLastID()
  self.MainPanel.WidgetBP.List_Dialogue:ClearItems()
  self.MainPanel.WidgetBP.List_Select:ClearItems()
  local dialogInfo = self.WP_AdventureSys:GetCurAdvDialog(readLastID)
  if not dialogInfo then
    _SP.Logger.LogWarn("s_WP_AUI_AdventureUIMain:GeneratedDialogList dialogInfo is nil")
    return
  end
  if readLastID == dialogInfo.DialogID or 0 == readLastID then
    if not dialogInfo:IsDialog() then
      self.MainPanel:AddNewOption(dialogInfo)
    else
      self.MainPanel:AddNewDialog(dialogInfo)
    end
    self.NowDialogObj = dialogInfo
  end
end

function s_WP_AUI_AdventureUIMain:AddNewContent(curDialogID)
  local dialogInfo = self.WP_AdventureSys:GetCurAdvDialog(curDialogID)
  if not dialogInfo then
    _SP.Logger.LogWarn("s_WP_AUI_AdventureUIMain:AddNewContent dialogInfo is nil")
    return
  end
  if dialogInfo:IsDialog() then
    self.MainPanel:TransToDialog(dialogInfo)
  else
    self.MainPanel:TransToOption(dialogInfo)
  end
  self.NowDialogObj = dialogInfo
end

function s_WP_AUI_AdventureUIMain:FinishShowNowDialog()
  local nextDialogID = self.WP_AdventureSys:MarkAsRead()
  if 0 == nextDialogID then
    return
  end
  local dialogInfo = self.WP_AdventureSys:GetCurAdvDialog(nextDialogID)
  if not dialogInfo then
    _SP.Logger.LogWarn("s_WP_AUI_AdventureUIMain:FinishShowNowDialog dialogInfo is nil")
    return
  end
  if dialogInfo:IsDialog() then
    self.MainPanel:AddNewDialog(dialogInfo)
  else
    self.MainPanel:AddNewOption(dialogInfo)
  end
  self.NowDialogObj = dialogInfo
end

function s_WP_AUI_AdventureUIMain:SelectOption(Params)
  if self.NowDialogObj then
    local selectID = self.NowDialogObj.Options[Params.SelectIndex].ID
    self.WP_AdventureSys:MarkAsRead(selectID)
  end
end

function s_WP_AUI_AdventureUIMain:GetNowDialogObj()
  return self.NowDialogObj
end

return s_WP_AUI_AdventureUIMain
