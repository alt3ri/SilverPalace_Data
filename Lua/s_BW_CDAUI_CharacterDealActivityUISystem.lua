local s_BW_CDAUI_CharacterDealActivityUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_CDAUI_CharacterDealActivityUISystem:OnConstruct(waitingList)
  self.AudioIdTab = {14461}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnInitialize(waitingList)
  self.CharacterDealActivityModule = self:GetOtherSubModule("CharacterDealActivity")
  self.CharacterDealActivityUIModule = self:GetOtherSubModule("CharacterDealActivityUI")
  self.UIShowData = nil
  self.CharacterDealController = nil
  self.RedPointBindID = self.CharacterDealActivityModule:BindUpdateActiveRedPointDelegate(self, self.OnUpdateActiveRedPoint)
  self.C_Activity = self.CharacterDealActivityModule:GetCharacterDealActivityTableData_C()
  self.CharacterID = 0
  self.CharacterData = {}
  self.ActivityID = 0
  self:LoadCharacterTableData()
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnInitializeNetworkData(waitingList)
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnActive()
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnClear(waitingList)
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnUnInitialize()
  if self.RedPointBindID then
    self.CharacterDealActivityModule:UnBindUpdateActiveRedPointDelegate(self.RedPointBindID)
  end
  self.CharacterData = {}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  self.ActivityID = 0
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnCoreTick(DeltaTime)
  local UIController = self:GetUIController()
  if UIController then
    UIController:OnCountdownTick(DeltaTime)
  end
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnUpdateActiveRedPoint(ActivePoint)
  self:BuildUIShowData()
  local UIController = self:GetUIController()
  if UIController then
    UIController:RefreshUI()
  end
end

function s_BW_CDAUI_CharacterDealActivityUISystem:BuildUIShowData()
  local Text_Title = self.C_Activity.Name
  local CharacterLimitInfo = self.CharacterDealActivityModule:GetCharacterLimitInfo()
  local Button_Short_Gold_Text, Button_Short_Black_Text, Text_Owned = 1030000217, 1030000216, 1030000219
  local TimeInfo = self.CharacterDealActivityModule:GetCharacterDealActivityTimeInfo()
  local MoneySum = _SP.NetWork:GetMoneyAmount(CharacterLimitInfo.moneyType)
  local ActiveRedPoint = self.CharacterDealActivityModule:GetActiveRedPoint()
  local Text_Subtitle = self.C_Activity.Desc
  local Text_Claim = 1030000214
  if CharacterLimitInfo.hasItem then
    Button_Short_Gold_Text = 1030000218
  elseif MoneySum >= CharacterLimitInfo.constNum then
    Text_Owned = 1030000220
  else
    Text_Owned = 1030000215
  end
  local itemID = 0
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    itemID = ItemTableReader:GetMoneyItemID(CharacterLimitInfo.moneyType)
  end
  self.UIShowData = {
    Text_Title = Text_Title,
    Button_Short_Gold_Text = Button_Short_Gold_Text,
    Button_Short_Black_Text = Button_Short_Black_Text,
    TimeInfo = TimeInfo,
    Text_Owned = Text_Owned,
    ActiveRedPoint = ActiveRedPoint,
    Text_Subtitle = Text_Subtitle,
    Text_Claim = Text_Claim,
    MoneyItemID = itemID,
    JumpSys = self.C_Activity.JumpSys,
    MoneySum = _SP.NetWork:GetMoneyAmount(CharacterLimitInfo.moneyType),
    CharacterLimitInfo = CharacterLimitInfo
  }
end

function s_BW_CDAUI_CharacterDealActivityUISystem:GetUIShowData()
  return self.UIShowData
end

function s_BW_CDAUI_CharacterDealActivityUISystem:UpdateTabRedPoint()
  local ActivityModule = self:GetOtherSubModule("Activity")
  ActivityModule:UpdateActivityListRedDot()
end

function s_BW_CDAUI_CharacterDealActivityUISystem:GetTimeStr()
  local TimeInfo = self.CharacterDealActivityModule:GetCharacterDealActivityTimeInfo()
  local StartTime, EndTime, TimeStr = TimeInfo.StartTime, TimeInfo.EndTime, ""
  local CurrTime = _SP.GameTimeClockSystem:GetCurrentTimeInZone()
  if StartTime > CurrTime then
    TimeStr = "\230\180\187\229\138\168\230\156\170\229\188\128\229\167\139"
  elseif EndTime < CurrTime then
    TimeStr = "\230\180\187\229\138\168\229\183\178\231\187\147\230\157\159"
  else
    local DiffSeconds = math.abs(os.difftime(EndTime, CurrTime))
    local Days = math.floor(DiffSeconds / 86400)
    local RemainingSeconds = DiffSeconds % 86400
    local Hours = math.floor(RemainingSeconds / 3600)
    RemainingSeconds = RemainingSeconds % 3600
    local Minutes = math.floor(RemainingSeconds / 60)
    local Seconds = RemainingSeconds % 60
    if Days > 0 then
      TimeStr = string.format("<Time d=%d h=%d></Time>", Days, Hours)
    elseif Hours > 0 then
      TimeStr = string.format("<Time h=%d m=%d></Time>", Hours, Minutes)
    elseif Minutes > 0 then
      TimeStr = string.format("<Time m=%d s=%d></Time>", Minutes, Seconds)
    elseif Seconds > 0 then
      TimeStr = string.format("<Time m=%d s=%d></Time>", Minutes, Seconds)
    end
    TimeStr = _SP.RichTextUtil.TryRichTextConversation(TimeStr)
  end
  return TimeStr
end

function s_BW_CDAUI_CharacterDealActivityUISystem:GetUIController()
  if not self.CharacterDealController then
    self.CharacterDealController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterDealActivityUI_Main")
  end
  return self.CharacterDealController
end

function s_BW_CDAUI_CharacterDealActivityUISystem:LoadCharacterTableData()
  local P_CharacterTable = _SP.DataManager.DBConfig.TableType.P_CharacterTable
  if not P_CharacterTable then
    return false
  end
  local P_Character = _SP.DataManager:GetTable(P_CharacterTable)
  for k, v in pairs(P_Character) do
    if not self.CharacterData[k] then
      self.CharacterData[k] = {}
    end
    local CharacterData = self.CharacterData[k]
    CharacterData.Identity_Type = v.Identity_Type
    CharacterData.Element_Type = v.Element_Type
    CharacterData.Rare_Type = v.Rare_Type
  end
  local C_CharacterTable = _SP.DataManager.DBConfig.TableType.C_CharacterClientTable
  if not C_CharacterTable then
    return false
  end
  local C_Character = _SP.DataManager:GetTable(C_CharacterTable)
  for k, v in pairs(C_Character) do
    if not self.CharacterData[k] then
      self.CharacterData[k] = {}
    end
    local CharacterData = self.CharacterData[k]
    CharacterData.Name = v.Name
    CharacterData.Title = v.Title
  end
  local C_IdentityTable = _SP.DataManager.DBConfig.TableType.C_IdentityTable
  if not C_IdentityTable then
    return false
  end
  for k, v in pairs(self.CharacterData) do
    if v.Identity_Type then
      local C_Identity = _SP.DataManager:GetTableRowByID(C_IdentityTable, v.Identity_Type) or {}
      v.IdentityWhiteIconPath = C_Identity.WhiteIconPath
    end
  end
end

function s_BW_CDAUI_CharacterDealActivityUISystem:GetCharacterData()
  return self.CharacterData
end

function s_BW_CDAUI_CharacterDealActivityUISystem:GetCharacterDataByID(CharacterId)
  local CharacterID = CharacterId or self.C_Activity.Param[4] or 0
  if CharacterID > 0 then
    local CharacterData = self.CharacterData[CharacterID]
    local ElementType, ElementData = CharacterData.Element_Type, {}
    local CharacterElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
    if CharacterElementTable then
      for _, v in pairs(CharacterElementTable) do
        if v.ID == ElementType then
          ElementData = v
        end
      end
    end
    CharacterData.ElementData = ElementData
    CharacterData.CharacterID = CharacterID
    return CharacterData
  else
    _SP.Logger.LogWarn("s_BW_CDAUI_CharacterDealActivityUISystem: GetCharacterDataByID() CharacterID is nil")
  end
end

function s_BW_CDAUI_CharacterDealActivityUISystem:UpdateNewMarkState()
  local ServerRedPoint = self.CharacterDealActivityModule:GetServerRedPoint()
  if 1 == ServerRedPoint then
    self.CharacterDealActivityModule:SendUpdateActiveRedPoint()
  end
end

function s_BW_CDAUI_CharacterDealActivityUISystem:SetActivityID(ActivityID)
  self.ActivityID = ActivityID or 0
end

function s_BW_CDAUI_CharacterDealActivityUISystem:GetActivityID()
  return self.ActivityID or 0
end

function s_BW_CDAUI_CharacterDealActivityUISystem:OnActivityIDChanged()
end

return s_BW_CDAUI_CharacterDealActivityUISystem
