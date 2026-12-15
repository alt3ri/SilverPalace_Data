local c_UMG_Common_PatrolMobLevel = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_Common_PatrolMobLevel:OnConstruct()
end

function c_UMG_Common_PatrolMobLevel:OnInitialize()
end

function c_UMG_Common_PatrolMobLevel:OnUnInitialize()
end

function c_UMG_Common_PatrolMobLevel:OnShow()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  local NPCMonsterSubModule = self.ParentSubModule:GetOtherSubModule("NPCMonster")
  if NPCMonsterSubModule then
    local Level = NPCMonsterSubModule:GetNPCLevelByWidgetCompID(self.SceneWidgetComponentID)
    self:UpdateLevel(Level)
  end
end

function c_UMG_Common_PatrolMobLevel:UpdateLevel(Level)
  if Level then
    self.WidgetBP.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. Level)
    self:SetLevelColor(Level)
  else
    self.WidgetBP.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. "00")
    self:SetLevelColor(0)
  end
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Common_PatrolMobLevel:SetLevelColor(MonsterLevel)
  local AverageLevel = 0
  local MonsterLevelWidgetColorTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MonsterLevelWidgetColor)
  if MonsterLevelWidgetColorTable then
    local CharacterNum = 0
    local SumOfLevel = 0
    local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      do
        local TeamCharacterIds = PlayerDetailDataModule:GetCurrentTeamList() or {}
        for _, CharacterId in pairs(TeamCharacterIds) do
          SumOfLevel = SumOfLevel + (PlayerDetailDataModule:GetCharacterLevel(CharacterId) or 0)
          CharacterNum = CharacterNum + 1
        end
      end
    end
    if CharacterNum > 0 then
      AverageLevel = SumOfLevel / CharacterNum
    end
    for k, v in pairs(MonsterLevelWidgetColorTable) do
      local bMinLevelValid = v.MinimumLevel < 0 or MonsterLevel >= AverageLevel + v.MinimumLevel
      local bMaxLevelValid = v.MaximumLevel > 0 and MonsterLevel <= AverageLevel + v.MaximumLevel
      if bMinLevelValid and bMaxLevelValid then
        self.WidgetBP.Text_Level:SetColorAndOpacity(self.WidgetBP.TextColor[v.Color])
        return
      end
    end
  end
  self.WidgetBP.Text_Level:SetColorAndOpacity(self.WidgetBP.TextColor[1])
end

return c_UMG_Common_PatrolMobLevel
