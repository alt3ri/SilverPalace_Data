local c_UMG_Chat_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Chat_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_NotSelect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Style_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_SelectStyleBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_NameBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Friend_Online_Img_Online_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Friend_Online_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PlayerHead_Img_PlayerHead_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Img_Frame_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    PlayerHead_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Fx_Img_SelectStyleBg_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Overlay_Level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
end

function c_UMG_Chat_List:OnUnInitialize()
  self:UnBindConversationSelectedDelegate()
  self:UnBindClickArea()
  self:UnRegisterConversationRedDot()
  self:CancelLoadIcon(self, self.OnStyleBgLoaded)
  self:CancelLoadIcon(self, self.OnStyleBgMaskLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadIconLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadFrameLoaded)
  self.ConversationEntry = nil
  self.EntryIndex = nil
  self.FriendData = nil
  self.bCanViewProfile = nil
  self.ChatMainUI = nil
end

function c_UMG_Chat_List:OnShow()
end

function c_UMG_Chat_List:OnHidden()
end

function c_UMG_Chat_List:GetChatMainUI()
  if self.ChatMainUI ~= nil then
    return self.ChatMainUI
  end
  local ParentController = self:GetParentController()
  self.ChatMainUI = ParentController and ParentController.ChatMainUI or nil
  return self.ChatMainUI
end

function c_UMG_Chat_List:BindConversationSelectedDelegate()
  local ChatMainUI = self:GetChatMainUI()
  if nil == ChatMainUI or nil == ChatMainUI.RegisterOnChatConversationSelectedDelegate then
    return
  end
  if nil ~= self.ConversationSelectedBindID then
    return
  end
  self.ConversationSelectedBindID = ChatMainUI:RegisterOnChatConversationSelectedDelegate(self, self.OnChatConversationSelected)
end

function c_UMG_Chat_List:UnBindConversationSelectedDelegate()
  local ChatMainUI = self:GetChatMainUI()
  if self.ConversationSelectedBindID == nil then
    return
  end
  if ChatMainUI and ChatMainUI.UnRegisterOnChatConversationSelectedDelegate then
    ChatMainUI:UnRegisterOnChatConversationSelectedDelegate(self.ConversationSelectedBindID)
  end
  self.ConversationSelectedBindID = nil
end

function c_UMG_Chat_List:BindUpdateFriendRemarkNameResultDelegate()
  local ParentController = self:GetParentController()
  if nil == ParentController then
    return
  end
  local Socialization = ParentController.Socialization or self:GetOtherSubModule("Socialization")
  if nil == Socialization or nil == Socialization.RegisterOnUpdateFriendRemarkNameResultDelegate then
    return
  end
  if nil ~= self.UpdateFriendRemarkNameResultBindID then
    return
  end
  self.UpdateFriendRemarkNameResultBindID = Socialization:RegisterOnUpdateFriendRemarkNameResultDelegate(self, self.OnUpdateFriendRemarkNameResult)
end

function c_UMG_Chat_List:UnBindUpdateFriendRemarkNameResultDelegate()
  if self.UpdateFriendRemarkNameResultBindID == nil then
    return
  end
  local ParentController = self:GetParentController()
  local Socialization = ParentController and ParentController.Socialization or self:GetOtherSubModule("Socialization")
  if Socialization and Socialization.UnRegisterOnUpdateFriendRemarkNameResultDelegate then
    Socialization:UnRegisterOnUpdateFriendRemarkNameResultDelegate(self.UpdateFriendRemarkNameResultBindID)
  end
  self.UpdateFriendRemarkNameResultBindID = nil
end

function c_UMG_Chat_List:OnUpdateFriendRemarkNameResult(UID, bSuccess)
  if true ~= bSuccess and 1 ~= tonumber(bSuccess) then
    return
  end
  local TargetUID = tonumber(UID)
  local PeerRoleID = self:GetPeerRoleID()
  if nil == TargetUID or nil == PeerRoleID or tonumber(PeerRoleID) ~= TargetUID then
    return
  end
  self.FriendData = self:ResolveFriendData()
  self:FormatPlayerName()
end

function c_UMG_Chat_List:OnChatConversationSelected(OldPeerRoleID, NewPeerRoleID)
  local PeerRoleID = self:GetPeerRoleID()
  if nil == PeerRoleID then
    return
  end
  if PeerRoleID ~= OldPeerRoleID and PeerRoleID ~= NewPeerRoleID then
    return
  end
  self:FormatSelectState()
  self:FormatPlayerName()
  self:FormatOnlineState()
end

function c_UMG_Chat_List:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  local ParentController = self:GetParentController()
  if nil == ParentController or nil == ParentController.GetConversationDataByIndex then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:OnEntryWidgetInitialized] parent controller or GetConversationDataByIndex missing, ParentControllerID=%s", tostring(self.ParentControllerID))
    return
  end
  local EntryInfo = ParentController:GetConversationDataByIndex(EntryIndex)
  if not EntryInfo or not EntryInfo.Data then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:OnEntryWidgetInitialized] Data missing, Index=%s", tostring(EntryIndex))
    return
  end
  self.ConversationEntry = EntryInfo
  self.EntryIndex = EntryIndex
  self.ChatMainUI = ParentController.ChatMainUI
  self.FriendData = self:ResolveFriendData()
  self.bCanViewProfile = self:CanViewFriendProfile()
  self:BindConversationSelectedDelegate()
  self:BindUpdateFriendRemarkNameResultDelegate()
  self:BindClickArea()
  self:RegisterConversationRedDot()
  self:FormatSelectState()
  self:FormatPlayerName()
  self:FormatOnlineState()
  self:FormatPlayerHead()
  self:FormatStyleBg()
end

function c_UMG_Chat_List:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  local Widget = EntryWidget or self.WidgetBP
  if nil ~= Widget and nil ~= Widget.Panel_Focus and nil ~= Widget.Panel_Focus.SetVisibility then
    Widget.Panel_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:UnBindConversationSelectedDelegate()
  self:UnBindUpdateFriendRemarkNameResultDelegate()
  self:UnBindClickArea()
  self:UnRegisterConversationRedDot()
  self:CancelLoadIcon(self, self.OnStyleBgLoaded)
  self:CancelLoadIcon(self, self.OnStyleBgMaskLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadIconLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadFrameLoaded)
  self.ConversationEntry = nil
  self.EntryIndex = nil
  self.FriendData = nil
  self.bCanViewProfile = nil
  self.ChatMainUI = nil
end

function c_UMG_Chat_List:GetRedDotUIModule()
  if self.RedDotUIModule ~= nil then
    return self.RedDotUIModule
  end
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  return self.RedDotUIModule
end

function c_UMG_Chat_List:RegisterConversationRedDot()
  self:UnRegisterConversationRedDot()
  local RedDotUIModule = self:GetRedDotUIModule()
  local PeerRoleID = self:GetPeerRoleID()
  local RedDotWidget = self.WidgetBP and self.WidgetBP.UMG_Common_RedDot
  if nil == RedDotUIModule or nil == PeerRoleID or nil == RedDotWidget then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:RegisterConversationRedDot] RedDotUI/PeerRoleID/UMG_Common_RedDot missing")
    return
  end
  self.RedDotRegisterID = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Socialization_Chat_ConversationTab, RedDotWidget, PeerRoleID)
end

function c_UMG_Chat_List:UnRegisterConversationRedDot()
  if self.RedDotRegisterID == nil then
    return
  end
  local RedDotUIModule = self:GetRedDotUIModule()
  if nil ~= RedDotUIModule then
    RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRegisterID)
  end
  self.RedDotRegisterID = nil
end

function c_UMG_Chat_List:GetPeerRoleID()
  local Data = self.ConversationEntry and self.ConversationEntry.Data
  return Data and tonumber(Data.PeerRoleID) or nil
end

function c_UMG_Chat_List:ResolveFriendData()
  local PeerRoleID = self:GetPeerRoleID()
  if nil == PeerRoleID or PeerRoleID <= 0 then
    return nil
  end
  local ParentController = self:GetParentController()
  local Socialization = ParentController and ParentController.Socialization
  if nil == Socialization then
    Socialization = self:GetOtherSubModule("Socialization")
  end
  if nil == Socialization or nil == Socialization.GetFriendData then
    return nil
  end
  return Socialization:GetFriendData(PeerRoleID)
end

function c_UMG_Chat_List:GetFriendProfile()
  local FriendData = self.FriendData
  return FriendData and FriendData.Profile or nil
end

function c_UMG_Chat_List:GetSocialization()
  local ParentController = self:GetParentController()
  local Socialization = ParentController and ParentController.Socialization
  if nil == Socialization then
    Socialization = self:GetOtherSubModule("Socialization")
  end
  return Socialization
end

function c_UMG_Chat_List:CanViewFriendProfile()
  local Profile = self:GetFriendProfile()
  local UID = Profile and Profile.UID or self:GetPeerRoleID()
  local Visibility = Profile and Profile.ProfileVisibility
  local Socialization = self:GetSocialization()
  if nil == Socialization or nil == Socialization.CanViewProfile then
    return true
  end
  return Socialization:CanViewProfile(UID, Visibility) == true
end

function c_UMG_Chat_List:IsSelected()
  local ChatMainUI = self:GetChatMainUI()
  local SelectedPeerRoleID = ChatMainUI and ChatMainUI.GetSelectedPeerRoleID and ChatMainUI:GetSelectedPeerRoleID() or nil
  local PeerRoleID = self:GetPeerRoleID()
  return nil ~= SelectedPeerRoleID and nil ~= PeerRoleID and SelectedPeerRoleID == PeerRoleID
end

function c_UMG_Chat_List:FormatSelectState()
  local bSelected = self:IsSelected()
  local Visible = UE.ESlateVisibility.SelfHitTestInvisible
  local Collapsed = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Panel_Select_Visibility", bSelected and Visible or Collapsed)
  self:SetWidgetLuaBindingValue("Panel_NotSelect_Visibility", bSelected and Collapsed or Visible)
  self:SetWidgetLuaBindingValue("Overlay_NameBg_Visibility", bSelected and Visible or Collapsed)
  self.WidgetBP:WBPSetSelect(bSelected)
end

function c_UMG_Chat_List:FormatPlayerName()
  local FriendData = self.FriendData
  local Profile = self:GetFriendProfile()
  local Nickname = tostring(Profile and Profile.Name or "")
  local NameWithCodeBase = "" ~= Nickname and Profile and Profile.GetNameWithCode and Profile:GetNameWithCode() or ""
  local RemarkName = FriendData and FriendData.RemarkName
  local bSelected = self:IsSelected()
  local NameStyle = bSelected and "S_Black38_A" or nil
  local RemarkStyle = bSelected and "S_Blue38_B" or "S_Blue38_O"
  local DisplayName
  if nil ~= RemarkName and "" ~= RemarkName then
    local NameWithCode = string.format("(%s)", NameWithCodeBase)
    if NameStyle then
      NameWithCode = string.format("<%s>%s</>", NameStyle, NameWithCode)
    end
    DisplayName = string.format("<%s>%s</>%s", RemarkStyle, tostring(RemarkName), NameWithCode)
  elseif "" ~= NameWithCodeBase then
    DisplayName = NameWithCodeBase
    if NameStyle then
      DisplayName = string.format("<%s>%s</>", NameStyle, DisplayName)
    end
  else
    local PeerRoleID = self:GetPeerRoleID()
    DisplayName = PeerRoleID and tostring(PeerRoleID) or ""
    if NameStyle and "" ~= DisplayName then
      DisplayName = string.format("<%s>%s</>", NameStyle, DisplayName)
    end
  end
  self:SetWidgetLuaBindingValue("Text_PlayerName_Text", DisplayName)
end

function c_UMG_Chat_List:FormatOnlineState()
  local OnlineWidget = self.WidgetBP and self.WidgetBP.Friend_Online
  local FriendData = self.FriendData
  if nil == OnlineWidget or type(FriendData) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatOnlineState] Friend_Online/FriendData invalid")
    return
  end
  local bOnline = FriendData.bOnline == true
  local ImgColor = OnlineWidget.ImgColor
  if nil ~= ImgColor then
    local Color = bOnline and ImgColor[1] or ImgColor[2]
    if nil ~= Color then
      self:SetWidgetLuaBindingValue("Friend_Online_Img_Online_ColorAndOpacity", _SP.TypeConversion.toLuaLinearColor(Color))
    else
      _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatOnlineState] color nil, bOnline=%s", tostring(bOnline))
    end
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatOnlineState] ImgColor missing")
  end
  local bSelected = self:IsSelected()
  local OnlineStyle
  if not bSelected then
    OnlineStyle = "H_Grey30_O_C"
  elseif bOnline then
    OnlineStyle = "H_Grey30_O_B"
  else
    OnlineStyle = "H_Grey30_O_A"
  end
  local OnlineText
  if bOnline then
    OnlineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200060)
  else
    local LastOnlineTime = FriendData.LastOnlineTime
    if type(LastOnlineTime) ~= "number" then
      LastOnlineTime = tonumber(LastOnlineTime) or 0
    end
    local Now = 0
    if _SP.GameTimeClockSystem and _SP.GameTimeClockSystem.GetGameServerTimeInSeconds then
      local ServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
      if type(ServerTime) == "number" then
        Now = ServerTime
      else
        Now = tonumber(ServerTime) or 0
      end
    end
    local Elapsed = math.max(0, Now - (LastOnlineTime or 0))
    local SECONDS_PER_MINUTE = 60
    local SECONDS_PER_HOUR = 3600
    local SECONDS_PER_DAY = 86400
    local DAYS_PER_MONTH_DISPLAY = 30
    if Elapsed < SECONDS_PER_MINUTE then
      OnlineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200061)
    elseif Elapsed < SECONDS_PER_HOUR then
      OnlineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200062, nil, math.floor(Elapsed / SECONDS_PER_MINUTE))
    elseif Elapsed < SECONDS_PER_DAY then
      OnlineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200063, nil, math.floor(Elapsed / SECONDS_PER_HOUR))
    elseif Elapsed < DAYS_PER_MONTH_DISPLAY * SECONDS_PER_DAY then
      OnlineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200064, nil, math.floor(Elapsed / SECONDS_PER_DAY))
    else
      OnlineText = _SP.MultiLanguageManager:TryGetLocalizedText(1011200065)
    end
  end
  self:SetWidgetLuaBindingValue("Friend_Online_Text_Online_Text", string.format("<%s>%s</>", OnlineStyle, OnlineText))
end

function c_UMG_Chat_List:FormatPlayerHead()
  local Profile = self:GetFriendProfile()
  if type(Profile) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatPlayerHead] Friend Profile invalid")
    return
  end
  local bCanViewProfile = self.bCanViewProfile
  if nil == bCanViewProfile then
    bCanViewProfile = self:CanViewFriendProfile()
  end
  local Socialization = self:GetSocialization()
  local HeadIconID, HeadFrameID
  if bCanViewProfile then
    self:SetWidgetLuaBindingValue("PlayerHead_Overlay_Level_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local Level = tonumber(Profile.Level) or 0
    self:SetWidgetLuaBindingValue("PlayerHead_Text_Level_Text", tostring(Level))
    local PlayerHead = self.WidgetBP and self.WidgetBP.PlayerHead
    local TextTitle = PlayerHead and PlayerHead.Text_Title
    if nil ~= TextTitle and nil ~= TextTitle.SetText then
      TextTitle:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1000012134))
    end
    HeadIconID = tonumber(Profile.HeadIconID) or 0
    HeadFrameID = tonumber(Profile.HeadFrameID) or 0
  else
    self:SetWidgetLuaBindingValue("PlayerHead_Overlay_Level_Visibility", UE.ESlateVisibility.Collapsed)
    HeadIconID = Socialization and Socialization:GetDefaultHeadIconID(Profile.Gender) or 0
    HeadFrameID = Socialization and Socialization:GetDefaultHeadFrameID() or 0
  end
  self:CancelLoadIcon(self, self.OnPlayerHeadIconLoaded)
  self:CancelLoadIcon(self, self.OnPlayerHeadFrameLoaded)
  local HeadIconRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadIconTable, HeadIconID)
  local HeadIconPath = HeadIconRow and HeadIconRow.AssetPath
  if type(HeadIconPath) == "string" and "" ~= HeadIconPath then
    self:LoadIcon(HeadIconPath, self, self.OnPlayerHeadIconLoaded)
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatPlayerHead] HeadIcon missing, ID=%s", tostring(HeadIconID))
  end
  local HeadFrameRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HeadFrameTable, HeadFrameID)
  local HeadFramePath = HeadFrameRow and HeadFrameRow.AssetPath
  if type(HeadFramePath) == "string" and "" ~= HeadFramePath then
    self:LoadIcon(HeadFramePath, self, self.OnPlayerHeadFrameLoaded)
  else
    _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatPlayerHead] HeadFrame missing, ID=%s", tostring(HeadFrameID))
  end
end

function c_UMG_Chat_List:OnPlayerHeadIconLoaded(Texture)
  if nil == Texture then
    return
  end
  self:SetWidgetLuaBindingValue("PlayerHead_Img_PlayerHead_SetBrushFromTexture", Texture)
end

function c_UMG_Chat_List:OnPlayerHeadFrameLoaded(Texture)
  if nil == Texture then
    return
  end
  self:SetWidgetLuaBindingValue("PlayerHead_Img_Frame_SetBrushFromTexture", Texture)
end

function c_UMG_Chat_List:FormatStyleBg()
  self:CancelLoadIcon(self, self.OnStyleBgLoaded)
  self:CancelLoadIcon(self, self.OnStyleBgMaskLoaded)
  local Profile = self:GetFriendProfile()
  local bCanViewProfile = self.bCanViewProfile
  if nil == bCanViewProfile then
    bCanViewProfile = self:CanViewFriendProfile()
  end
  local Socialization = self:GetSocialization()
  local DefaultDecorationID = Socialization and Socialization:GetDefaultDecorationID() or 0
  local DecorationID = tonumber(Profile and Profile.DecorationID) or 0
  if not bCanViewProfile then
    DecorationID = DefaultDecorationID
  end
  local StylePath, MaskPath
  if DecorationID > 0 then
    local DecorationRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ProfileDecorationTable, DecorationID)
    if nil == DecorationRow then
      _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatStyleBg] Decoration missing, ID=%s", tostring(DecorationID))
    else
      StylePath = DecorationRow.StrapPath
      if type(StylePath) ~= "string" or "" == StylePath then
        _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatStyleBg] Artwork/Strap path missing, ID=%s", tostring(DecorationID))
        StylePath = nil
      end
      MaskPath = DecorationRow.DecalPath
      if type(MaskPath) ~= "string" or "" == MaskPath then
        _SP.Logger.LogWarn("[c_UMG_Chat_List:FormatStyleBg] DecalPath missing, ID=%s", tostring(DecorationID))
        MaskPath = nil
      end
    end
  end
  local Visibility = nil ~= StylePath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("CanvasPanel_Style_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("Img_SelectStyleBg_Visibility", Visibility)
  if nil ~= StylePath then
    self:LoadIcon(StylePath, self, self.OnStyleBgLoaded)
  end
  local MaskVisibility = nil ~= MaskPath and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Fx_Img_SelectStyleBg_Mask_Visibility", MaskVisibility)
  if nil ~= MaskPath then
    self:LoadIcon(MaskPath, self, self.OnStyleBgMaskLoaded)
  end
end

function c_UMG_Chat_List:OnStyleBgLoaded(Texture)
  if nil == Texture then
    return
  end
  self:SetStyleBgTextureParam(self.WidgetBP and self.WidgetBP.Img_StyleBg, Texture)
  self:SetStyleBgTextureParam(self.WidgetBP and self.WidgetBP.Img_SelectStyleBg, Texture)
end

function c_UMG_Chat_List:OnStyleBgMaskLoaded(Texture)
  if nil == Texture then
    return
  end
  self:SetStyleBgTextureParam(self.WidgetBP and self.WidgetBP.Fx_Img_SelectStyleBg_Mask, Texture)
end

function c_UMG_Chat_List:SetStyleBgTextureParam(ImageWidget, Texture)
  if nil == ImageWidget or nil == ImageWidget.GetDynamicMaterial then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:SetStyleBgTextureParam] Image widget missing")
    return
  end
  local Material = ImageWidget:GetDynamicMaterial()
  if nil == Material then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:SetStyleBgTextureParam] DynamicMaterial missing")
    return
  end
  Material:SetTextureParameterValue("BaseColorTexture", Texture)
end

function c_UMG_Chat_List:BindClickArea()
  self:UnBindClickArea()
  local ClickArea = self.WidgetBP and self.WidgetBP.Btn_ClickArea
  if nil == ClickArea or nil == ClickArea.OnClicked then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:BindClickArea] Btn_ClickArea.OnClicked missing")
    return
  end
  self.ClickAreaBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickArea.OnClicked, self, self.OnClickAreaClicked)
end

function c_UMG_Chat_List:UnBindClickArea()
  if self.ClickAreaBindID == nil then
    return
  end
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ClickAreaBindID)
  self.ClickAreaBindID = nil
end

function c_UMG_Chat_List:OnClickAreaClicked()
  local PeerRoleID = self:GetPeerRoleID()
  if nil == PeerRoleID then
    return
  end
  local ChatMainUI = self:GetChatMainUI()
  if nil == ChatMainUI or nil == ChatMainUI.SelectConversation then
    _SP.Logger.LogWarn("[c_UMG_Chat_List:OnClickAreaClicked] ChatMainUI.SelectConversation missing")
    return
  end
  local OldPeerRoleID = ChatMainUI.GetSelectedPeerRoleID and ChatMainUI:GetSelectedPeerRoleID() or nil
  local ListIndex = (tonumber(self.EntryIndex) or 0) + 1
  ChatMainUI:SelectConversation(PeerRoleID, true, ListIndex)
  if OldPeerRoleID == PeerRoleID then
    return
  end
  if nil == ChatMainUI.RequestClearChatUnread then
    return
  end
  ChatMainUI:RequestClearChatUnread(PeerRoleID)
  if nil ~= OldPeerRoleID then
    ChatMainUI:RequestClearChatUnread(OldPeerRoleID)
  end
end

return c_UMG_Chat_List
