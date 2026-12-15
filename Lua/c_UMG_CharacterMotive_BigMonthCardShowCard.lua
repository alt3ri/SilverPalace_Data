local c_UMG_CharacterMotive_BigMonthCardShowCard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_BigMonthCardShowCard:OnInitialize()
  self.UISystem = self:GetSubModuleSystem("System")
end

function c_UMG_CharacterMotive_BigMonthCardShowCard:OnUnInitialize()
end

function c_UMG_CharacterMotive_BigMonthCardShowCard:OnShow()
  self:SetMainPageTabShortcutKeyEnable(false)
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_BigMonthCardShowCard UISystem is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_BigMonthCardShowCard PlayerDetailDataModule is nil")
    return
  end
  local CurrMotiveID = self.UISystem:GetCurrCheckMotiveID()
  if not CurrMotiveID or CurrMotiveID <= 0 then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_BigMonthCardShowCard CurrMotiveID is invalid: %s", tostring(CurrMotiveID))
    return
  end
  local MotiveItemID = PlayerDetailDataModule:GetItemIDByMotiveID(CurrMotiveID, true)
  if not MotiveItemID then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_BigMonthCardShowCard MotiveItemID is nil, CurrMotiveID: %s", tostring(CurrMotiveID))
    return
  end
  local MotiveData
  if self.UISystem:GetIsPreviewMaxLevel() then
    local MaxRefine = PlayerDetailDataModule:GetMotiveMaxRefineByTableID(CurrMotiveID)
    MotiveData = PlayerDetailDataModule:BuildMotiveMaxPreviewData(MotiveItemID, MaxRefine)
  else
    MotiveData = PlayerDetailDataModule:BuildMotivePreviewData(MotiveItemID)
  end
  if not MotiveData then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_BigMonthCardShowCard MotiveData is nil, CurrMotiveID: %s", tostring(CurrMotiveID))
    return
  end
  local MotiveArtWorkPath = MotiveData:GetMotiveArtworkPath()
  local bValidMotiveArtWork = MotiveArtWorkPath and "" ~= MotiveArtWorkPath
  if not bValidMotiveArtWork then
    _SP.Logger.LogWarn("c_UMG_CharacterMotive_BigMonthCardShowCard \229\138\168\230\156\186\239\188\136\228\184\147\230\173\166\239\188\137\229\141\161\233\157\162\232\181\132\230\186\144\229\173\152\229\156\168\233\151\174\233\162\152! ")
    return
  end
  self:CancelLoadIcon(self, self.OnLoadMotiveArtwork)
  self.WidgetBP.Icon_MotiveCard:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:LoadIcon(MotiveArtWorkPath, self, self.OnLoadMotiveArtwork, self.WidgetBP.Icon_MotiveCard)
end

function c_UMG_CharacterMotive_BigMonthCardShowCard:OnLoadMotiveArtwork(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetTextures(Texture, Texture, true)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_CharacterMotive_BigMonthCardShowCard:OnHidden()
  self:CancelLoadIcon(self, self.OnLoadMotiveArtwork)
  self:SetMainPageTabShortcutKeyEnable(true)
end

function c_UMG_CharacterMotive_BigMonthCardShowCard:SetMainPageTabShortcutKeyEnable(bEnable)
  local Main_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard")
  if Main_Lua then
    Main_Lua:SetTabShortcutKeyEnable(bEnable)
  end
end

function c_UMG_CharacterMotive_BigMonthCardShowCard:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_CharacterMotive_BigMonthCardShowCard
