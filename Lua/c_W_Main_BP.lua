local c_W_Main_BP = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_W_Main_BP:OnInitialize()
  self.IndexStrTab = {
    "0",
    "1",
    "2",
    "3",
    "4",
    "5"
  }
  self.Text1 = "\233\154\190\229\186\166"
  self.Text2 = "\231\180\175\232\174\161"
  self.UsrName = "\231\142\169\229\174\182\230\152\181\231\167\176AAA"
  self.GuildName = "\229\183\165\228\188\154\229\144\141\229\173\151\229\133\180\230\172\163\231\189\145\229\144\167"
  self.TextGuildRanking = "\229\183\165\228\188\154\230\142\146\232\161\140\230\166\156\230\142\146\229\144\141No.99999"
  self.ScoreLevelTab = {
    20,
    40,
    60,
    90,
    120
  }
  self.CurScore = 45
  self.CurQuantity = 9999
  self.RewardsCount = 3
  self.WidgetBP.W_BelowPanel_BP.Button_144.OnClicked:Add(_SP.GetWorld(), self.GotoRedeemAward)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TextGuildRanking", self.TextGuildRanking)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UsrName", self.UsrName)
  self:InitDiffBtnData()
  self:InitScoreData()
  self:InitRightPanelData()
end

function c_W_Main_BP:InitDiffBtnData()
  local DiffBtnVarNamePre = "TextDiffBtnName_"
  local ChildCount = self.WidgetBP.W_DifficultyPanel_BP.CanvasPanel_786:GetChildrenCount()
  if ChildCount > 6 then
    ChildCount = 6
  end
  for i = 1, ChildCount do
    local Index = i - 1
    local DiffBtnVarNameTemp = DiffBtnVarNamePre .. self.IndexStrTab[i]
    local DiffBtnNameTemp = self.Text1 .. tostring(i)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID(DiffBtnVarNameTemp, DiffBtnNameTemp)
    local BtnName = "W_DifficultyButton_BP"
    if Index > 0 then
      BtnName = BtnName .. "_" .. self.IndexStrTab[i]
    else
      self:OnClickedDifficultyBtn(0)
    end
    self.WidgetBP.W_DifficultyPanel_BP[BtnName].Button.OnClicked:Add(_SP.GetWorld(), function()
      self:OnClickedDifficultyBtn(Index)
    end)
  end
end

function c_W_Main_BP:InitScoreData()
  local StrTemp = ""
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("GuildName", self.GuildName)
  local CountDigits = self:CountDigits(self.CurScore)
  local ZeroCount = 4 - CountDigits
  if ZeroCount > 0 then
    for i = 1, ZeroCount do
      StrTemp = StrTemp .. "0"
    end
  end
  StrTemp = StrTemp .. tostring(self.CurScore)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("CurScore", StrTemp)
  StrTemp = tostring(self.CurQuantity)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("CurQuantity", StrTemp)
  local ScorePercent = 0
  local StrTempKey = ""
  for i = 1, 5 do
    StrTempKey = "BelowItemShowText_" .. tostring(self.IndexStrTab[i])
    StrTemp = self.Text2 .. tostring(self.ScoreLevelTab[i])
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID(StrTempKey, StrTemp)
    if self.CurScore > self.ScoreLevelTab[i] then
      ScorePercent = 0.2 * i + 0.03
      StrTempKey = "BelowItemSwitIndex_" .. tostring(self.IndexStrTab[i])
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID(StrTempKey, 1)
    end
  end
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IntegralProgress", ScorePercent)
end

function c_W_Main_BP:InitRightPanelData()
  self.WidgetBP.W_RightPanel_BP.Button_253.OnClicked:Add(_SP.GetWorld(), self.GotoAddAwardCount)
  self.WidgetBP.W_RightPanel_BP.Button_366.OnClicked:Add(_SP.GetWorld(), self.OnClickedMatchSearch)
  self.WidgetBP.W_RightPanel_BP.Button.OnClicked:Add(_SP.GetWorld(), self.OnClickedTeamChallenge)
  self.WidgetBP.W_RightPanel_BP.Button_73.OnClicked:Add(_SP.GetWorld(), self.OnClickedHelpBtn)
  local TempStrVal = tostring(self.RewardsCount)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("RightPanelGetRewardCount", TempStrVal)
  self.bindId1 = _SP.DelegateEntry:RegisterContainerRefresh(self.WidgetBP.W_RightPanel_BP.FallView.OnSimpleFallViewRefreshItem, self, self.UpdateRewardItemBag)
  self.bindId2 = _SP.DelegateEntry:RegisterContainerRefresh(self.WidgetBP.W_RightPanel_BP.FallView_1.OnSimpleFallViewRefreshItem, self, self.UpdateRewardItemBagTeam)
end

function c_W_Main_BP:CountDigits(number)
  local digits = 0
  local Num = number
  while Num >= 1 do
    Num = Num / 10
    digits = digits + 1
  end
  return digits
end

function c_W_Main_BP:GotoRedeemAward()
  _SP.Logger.Log("\232\167\166\229\143\145\231\130\185\229\135\187 \229\137\141\229\190\128\229\133\145\230\141\162 \230\140\137\233\146\174")
end

function c_W_Main_BP:GotoAddAwardCount()
  _SP.Logger.Log("\232\167\166\229\143\145\231\130\185\229\135\187 \229\137\141\229\190\128\229\162\158\229\138\160\229\137\169\228\189\153\229\165\150\229\138\177\230\172\161\230\149\176 \230\140\137\233\146\174")
end

function c_W_Main_BP:OnClickedMatchSearch()
  _SP.Logger.Log("\232\167\166\229\143\145\231\130\185\229\135\187 \229\140\185\233\133\141\230\144\156\231\180\162 \230\140\137\233\146\174")
end

function c_W_Main_BP:OnClickedTeamChallenge()
  _SP.Logger.Log("\232\167\166\229\143\145\231\130\185\229\135\187 \231\187\132\233\152\159\230\140\145\230\136\152 \230\140\137\233\146\174")
end

function c_W_Main_BP:OnClickedHelpBtn()
  _SP.Logger.Log("\232\167\166\229\143\145\231\130\185\229\135\187 \230\132\159\229\143\185\229\143\183\230\177\130\229\138\169 \230\140\137\233\146\174")
end

function c_W_Main_BP:UpdateRewardItemBag()
end

function c_W_Main_BP:UpdateRewardItemBagTeam()
end

function c_W_Main_BP:OnShow()
end

function c_W_Main_BP:OnClickedDifficultyBtn(Index)
  _SP.Logger.Log("c_W_Main_BP:OnClickedDifficultyBtn:", Index)
  if self.CurDifficultyBtnSelectedIndex == Index then
    return
  end
  local DiffBtnBgOpacityName = "DiffBtnBgOpacity_"
  if self.CurDifficultyBtnSelectedIndex ~= nil then
    local DiffBtnBgOpacityNameHere = DiffBtnBgOpacityName .. self.IndexStrTab[self.CurDifficultyBtnSelectedIndex + 1]
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID(DiffBtnBgOpacityNameHere, 0)
  end
  self.CurDifficultyBtnSelectedIndex = Index
  DiffBtnBgOpacityName = DiffBtnBgOpacityName .. self.IndexStrTab[self.CurDifficultyBtnSelectedIndex + 1]
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID(DiffBtnBgOpacityName, 1)
  local DiffBtnVarNameTemp = "TextDiffBtnName_" .. self.IndexStrTab[self.CurDifficultyBtnSelectedIndex + 1]
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("CurDifficultyLevel", self.ViewModel[DiffBtnVarNameTemp])
end

function c_W_Main_BP:OnHidden()
end

function c_W_Main_BP:OnUnInitialize()
  self.WidgetBP.W_BelowPanel_BP.Button_144.OnClicked:Remove(_SP.GetWorld(), self.GotoRedeemAward)
  local ChildCount = self.WidgetBP.W_DifficultyPanel_BP.CanvasPanel_786:GetChildrenCount()
  if ChildCount > 6 then
    ChildCount = 6
  end
  for i = 1, ChildCount do
    local Index = i - 1
    local BtnName = "W_DifficultyButton_BP"
    if Index > 0 then
      BtnName = BtnName .. "_" .. self.IndexStrTab[i]
    end
    self.WidgetBP.W_DifficultyPanel_BP[BtnName].Button.OnClicked:Remove(_SP.GetWorld(), function()
      self:OnClickedDifficultyBtn(Index)
    end)
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.bindId2)
  self.WidgetBP.W_RightPanel_BP.Button_253.OnClicked:Remove(_SP.GetWorld(), self.GotoAddAwardCount)
  self.WidgetBP.W_RightPanel_BP.Button_366.OnClicked:Remove(_SP.GetWorld(), self.OnClickedMatchSearch)
  self.WidgetBP.W_RightPanel_BP.Button.OnClicked:Remove(_SP.GetWorld(), self.OnClickedTeamChallenge)
  self.WidgetBP.W_RightPanel_BP.Button_73.OnClicked:Remove(_SP.GetWorld(), self.OnClickedHelpBtn)
end

return c_W_Main_BP
