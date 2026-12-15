local c_UMG_SkinMysteryBox_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Jump_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Limit_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Remain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_DrawProgressTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Addition_Text_Addition_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SkinMysteryBox_Detiles_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Icon_Currency_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_CornerTag_Common_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SkinMysteryBox_TestDrive_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Btn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Detiles_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ActivityModule = self:GetOtherSubModule("Activity")
  if not self.ActivityModule then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Main:OnInitialize() ActivityModule is nil")
    return
  end
  self.MysteryBoxUISystem = self.ParentSubModule:GetActivitySkinMysteryBoxUISystem()
  if not self.MysteryBoxUISystem then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Main:OnInitialize() MysteryBoxUISystem is nil")
    return
  end
  self.SkinBlindBoxModule = self:GetOtherSubModule("SkinBlindBox")
  if not self.SkinBlindBoxModule then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Main:OnInitialize() SkinBlindBoxModule is nil")
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Main:OnInitialize() PopupModule is nil")
  end
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_Title)
  if not self.TitleController then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Main:OnInitialize() TitleController is nil")
  end
  self.MovieLoadFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.MoviePlayerPanel_BG.OnMovieLoadFinish, self, self.OnMovieLoadFinish)
  self.DrawPendingTickHandle = nil
  self:ResetParam()
  self:SetWidgetLuaBindingLocalizedText("Text_Jump_Text", 1040500072)
  self:SetWidgetLuaBindingLocalizedText("Text_Remain_Text", 1040500066)
  self:SetWidgetLuaBindingLocalizedText("UMG_Addition_Text_Addition_Text", 1040500064)
  self:SetWidgetLuaBindingLocalizedText("UMG_SkinMysteryBox_Detiles_Text_Content_Text", 1040500069)
  self:SetWidgetLuaBindingLocalizedText("UMG_SkinMysteryBox_TestDrive_Text_Content_Text", 1040500070)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Text_Info_Text", 1040500068)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_WBPText", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_1_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Detiles_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_2_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_Btn_Key_Console_WBPText", 1000001004)
  self.WidgetBP.UMG_CornerTag_Common.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1040500067))
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Btn, 1, false)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false)
end

function c_UMG_SkinMysteryBox_Main:OnUnInitialize()
  self:UnRegisterUIDelegates()
  self:StopDrawPendingTick()
  if self.MovieLoadFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MovieLoadFinishHandle)
    self.MovieLoadFinishHandle = nil
  end
end

function c_UMG_SkinMysteryBox_Main:OnShow()
  self:RegisterUIDelegates()
  self.ActivityModule:OnOtherActivitySubSystemActive(0, self, true)
  self.ActivityModule:AddActivityDetailCurrencyFocusObserver(self.WidgetBP, self.WidgetBP.UMG_Btn)
  self:ResetParam()
  self:UpdateInfo()
  self:RefreshSkipCheckBox()
end

function c_UMG_SkinMysteryBox_Main:OnHidden()
  if self.ActivityModule then
    self.ActivityModule:RemoveActivityDetailCurrencyFocusObserver()
  end
  self:UnRegisterUIDelegates()
  self:ResetParam()
  self.ViewModel:CloseWidget("UMG_SkinMysteryBox_Details_Popup")
  self:StopDrawPendingTick()
  self.WidgetBP.UMG_Btn:SetIsEnabled(true)
end

function c_UMG_SkinMysteryBox_Main:ResetParam()
  self.ActivityID = 0
  self:CloseBackgroundVideo()
end

function c_UMG_SkinMysteryBox_Main:UpdateInfo()
  if not self.MysteryBoxUISystem then
    return
  end
  self.ActivityID = self.MysteryBoxUISystem:GetActivityID()
  self:UpdateTitle()
  self:UpdateShowCaseVideo()
  self:UpdateDrawProgressText()
  self:UpdateDrawButtonInfo()
end

function c_UMG_SkinMysteryBox_Main:UpdateDrawProgressText()
  local Config = self.MysteryBoxUISystem:GetBlindBoxConfig()
  if not Config then
    return
  end
  local DrawnCount = Config.PullCount or 0
  local TotalCount = Config.PityRemainCount or 0
  self:SetWidgetLuaBindingValue("Txt_Limit_1_Text", string.format("<H_Yellow52_O>%d</>/%d", DrawnCount, TotalCount))
  self:SetWidgetLuaBindingLocalizedText("Text_DrawProgressTitle_Text", 1040500065, nil, TotalCount)
end

function c_UMG_SkinMysteryBox_Main:UpdateDrawButtonInfo()
  local Config = self.MysteryBoxUISystem:GetBlindBoxConfig()
  if not Config then
    return
  end
  local ConstMoneyID = Config.ConstMoneyID or 0
  local bFinished = Config.ConstMoneyNum == nil
  local ConstMoneyNum = Config.ConstMoneyNum or 0
  local bFree = not bFinished and 0 == ConstMoneyNum
  self.WidgetBP.UMG_Btn:WBPSetDisableNotHit(bFinished)
  local CurrencyText = string.format("\195\151%d", ConstMoneyNum)
  self:SetWidgetLuaBindingValue("UMG_Btn_Text_Currency_Text", CurrencyText)
  self:SetWidgetLuaBindingValue("UMG_CornerTag_Common_Visibility", bFree and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if ConstMoneyID > 0 then
    _SP.UIManager.UIIconManager:LoadItemIcon(ConstMoneyID, self, self.OnLoadCoinIcon)
  end
end

function c_UMG_SkinMysteryBox_Main:OnLoadCoinIcon(TextureAsset)
  if not TextureAsset then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Btn_Icon_Currency_SetBrushFromTexture", TextureAsset)
end

function c_UMG_SkinMysteryBox_Main:UpdateTitle()
  if not self.TitleController or self.ActivityID <= 0 then
    return
  end
  local ActivityData = self.ActivityModule:GetActivityData(self.ActivityID)
  if not ActivityData or not ActivityData.bValid then
    return
  end
  self.TitleController:SetContent(ActivityData.Name, ActivityData.Desc, ActivityData.StartTime, ActivityData.EndTime, false)
end

function c_UMG_SkinMysteryBox_Main:UpdateShowCaseVideo()
  local ShowCaseVideo = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BlindBoxConstConfig, "BlindBox_BgVideo")
  if _SP.SPUtil.IsNullOrEmpty(ShowCaseVideo) then
    ShowCaseVideo = self.ParentSubModule.SubModuleConfig.BgVideoPath
  end
  if self.ShowCaseVideo == ShowCaseVideo then
    return
  end
  self:CloseBackgroundVideo()
  if _SP.SPUtil.IsNullOrEmpty(ShowCaseVideo) then
    return
  end
  local MoviePath = _SP.PathUtil.GetMoviePath(ShowCaseVideo)
  if _SP.SPUtil.IsNullOrEmpty(MoviePath) then
    _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Main:UpdateShowCaseVideo() MoviePath is empty, path:%s", tostring(ShowCaseVideo))
    return
  end
  self.ShowCaseVideo = ShowCaseVideo
  self.WidgetBP.MoviePlayerPanel_BG:OpenSourceByPath(MoviePath, true)
end

function c_UMG_SkinMysteryBox_Main:OnMovieLoadFinish()
  self.WidgetBP.MoviePlayerPanel_BG:SetLooping(true)
  self.WidgetBP.MoviePlayerPanel_BG:Play()
end

function c_UMG_SkinMysteryBox_Main:RegisterUIDelegates()
  if not self.MysteryBoxUISystem then
    return
  end
  if not self.DataRefreshHandle then
    self.DataRefreshHandle = self.MysteryBoxUISystem:RegisterDataRefreshDelegate(self, self.OnMysteryBoxDataRefresh)
  end
  if self.SkinBlindBoxModule and not self.CoinExchangeHandle then
    self.CoinExchangeHandle = self.SkinBlindBoxModule:RegisterCoinExchangeDelegate(self, self.OnCoinExchange)
  end
end

function c_UMG_SkinMysteryBox_Main:UnRegisterUIDelegates()
  if self.MysteryBoxUISystem and self.DataRefreshHandle then
    self.MysteryBoxUISystem:UnRegisterDataRefreshDelegate(self.DataRefreshHandle)
    self.DataRefreshHandle = nil
  end
  if self.SkinBlindBoxModule and self.CoinExchangeHandle then
    self.SkinBlindBoxModule:UnRegisterCoinExchangeDelegate(self.CoinExchangeHandle)
    self.CoinExchangeHandle = nil
  end
end

function c_UMG_SkinMysteryBox_Main:OnMysteryBoxDataRefresh(ActivityID)
  self:UpdateInfo()
end

function c_UMG_SkinMysteryBox_Main:OnCoinExchange(Result, CoinCount, bDrawExchange)
  if 0 ~= Result or not bDrawExchange then
    return
  end
  local ActivityID = self.MysteryBoxUISystem:GetActivityID()
  if ActivityID <= 0 then
    return
  end
  _SP.Logger.LogFormat("c_UMG_SkinMysteryBox_Main:OnCoinExchange auto draw ActivityID:%d", ActivityID)
  self.MysteryBoxUISystem:RequestDraw()
end

function c_UMG_SkinMysteryBox_Main:RefreshSkipCheckBox()
  local bSkip = self.SkinBlindBoxModule ~= nil and self.SkinBlindBoxModule:IsSkipAnimation() or false
  self.WidgetBP.UMG_Common_CheckBox:WBPSetActive(bSkip)
end

function c_UMG_SkinMysteryBox_Main:BindEvent_UMG_Common_CheckBox_ButtonClickedEvent()
  if not self.SkinBlindBoxModule then
    return
  end
  local bSkip = not self.SkinBlindBoxModule:IsSkipAnimation()
  self.SkinBlindBoxModule:SetSkipAnimation(bSkip)
  self:RefreshSkipCheckBox()
end

function c_UMG_SkinMysteryBox_Main:BindEvent_UMG_SkinMysteryBox_Item_Btn_Click_OnClicked()
  self:CloseBackgroundVideo()
  self.ViewModel:OpenWidget("UMG_SkinMysteryBox_MoviePlayer")
end

function c_UMG_SkinMysteryBox_Main:CloseBackgroundVideo()
  self.WidgetBP.MoviePlayerPanel_BG:Close()
  self.ShowCaseVideo = nil
end

function c_UMG_SkinMysteryBox_Main:ReopenBackgroundVideo()
  if not self.bIsShow then
    return
  end
  self:UpdateShowCaseVideo()
end

function c_UMG_SkinMysteryBox_Main:BindEvent_UMG_Btn_ButtonClickedEvent()
  if self.MysteryBoxUISystem:RequestDraw(true) then
    self.WidgetBP.UMG_Btn:SetIsEnabled(false)
    self:StartDrawPendingTick()
  end
end

function c_UMG_SkinMysteryBox_Main:StartDrawPendingTick()
  if self.DrawPendingTickHandle then
    return
  end
  self.DrawPendingTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnDrawPendingTick)
end

function c_UMG_SkinMysteryBox_Main:StopDrawPendingTick()
  if not self.DrawPendingTickHandle then
    return
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.DrawPendingTickHandle)
  self.DrawPendingTickHandle = nil
end

function c_UMG_SkinMysteryBox_Main:OnDrawPendingTick()
  if self.SkinBlindBoxModule and self.SkinBlindBoxModule:IsDrawPending() then
    return
  end
  self:StopDrawPendingTick()
  self.WidgetBP.UMG_Btn:SetIsEnabled(true)
end

function c_UMG_SkinMysteryBox_Main:BindEvent_UMG_SkinMysteryBox_Detiles_Btn_Click_OnClicked()
  self.ViewModel:OpenWidget("UMG_SkinMysteryBox_Details_Popup")
end

function c_UMG_SkinMysteryBox_Main:BindEvent_UMG_Addition_Btn_Click_OnClicked()
  local AdditionRewards = self.MysteryBoxUISystem:GetAdditionRewards()
  local ItemIDList = {}
  for _, RewardData in ipairs(AdditionRewards) do
    ItemIDList[#ItemIDList + 1] = RewardData.ItemID
  end
  if self.PopupModule and #ItemIDList > 0 then
    self.PopupModule:OnShowPropsTips({ItemListIds = ItemIDList, CurClickIndex = 1})
  end
end

return c_UMG_SkinMysteryBox_Main
