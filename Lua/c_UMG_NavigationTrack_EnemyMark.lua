local c_UMG_NavigationTrack_EnemyMark = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")
local SP_UILib = UE.USPUIFunctionLibrary

function c_UMG_NavigationTrack_EnemyMark:OnInitialize()
  self.NavSubModule = self:GetOtherSubModule("NavigationSubModule")
  if self.NavSubModule ~= nil then
    self.NavSys = self.NavSubModule:GetSubModuleSystem("Navigation")
  end
  self.NavigationUISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  self.NavigationTrackManager = self.ParentSubModule:GetSubModuleSystem("NavigationTrackManager")
  self.IsMonsterAttacking = false
  self.WaringType = -1
  self:RegisterTick()
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_EnemyMark:OnUnInitialize()
  self:UnRegisterTick()
end

function c_UMG_NavigationTrack_EnemyMark:OnTick(DeltaTime)
  self:RefreshDisplay(DeltaTime)
end

function c_UMG_NavigationTrack_EnemyMark:OnShow()
  self:PlayAnimation("_Common_In", 0, 1)
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_EnemyMark:OnHidden()
end

function c_UMG_NavigationTrack_EnemyMark:RefreshDisplay(DeltaTime)
  if not self.NavSubModule then
    self.NavSubModule = self:GetOtherSubModule("NavigationSubModule")
    if self.NavSubModule then
      self.NavSys = self.NavSubModule:GetSubModuleSystem("Navigation")
    end
  end
  if not self.NavSubModule or not self.NavSys then
    return
  end
  if self.WidgetBP ~= nil then
    local PointInfo = self.NavSys:GetNavPointInfo(self.NavType, self.PointID)
    if PointInfo then
      local MonsterModule = self:GetOtherSubModule("MonsterTrackModule")
      if not MonsterModule then
        return
      end
      local IsAttacking = MonsterModule:GetIsAttacking(PointInfo.PointID)
      IsAttacking = IsAttacking and MonsterModule:GetIsAttacking(PointInfo.PointID)
      local WaringType = MonsterModule:GetMonsterAttackWarningType(PointInfo.PointID)
      local CircularMark = self.WidgetBP.CircularMark
      if CircularMark then
        local MonsterType = MonsterModule:GetMonsterType(PointInfo.PointID)
        local MarkKind = UE.ESpecialCircularMarkKind.Elite
        if MonsterType == UE.ESP_MonsterType.Normal then
          MarkKind = UE.ESpecialCircularMarkKind.Normal
        end
        if CircularMark:GetMarkKind() ~= MarkKind then
          CircularMark:SetMarkKind(MarkKind)
        end
      end
      self:UpdateMonsterNavIconAnima(IsAttacking, WaringType)
      local ToPlayerDistance = -self.NavSubModule:GetTargetDistanceSquareToPlayer(PointInfo.UIWorldLocation.X, PointInfo.UIWorldLocation.Y, PointInfo.UIWorldLocation.Z)
      if IsAttacking or WaringType ~= UE.ESPAttackWarningType.None then
        ToPlayerDistance = 0
      end
      self.NavigationTrackManager:SetTrackZOrderByControllerId(self.ControllerID, ToPlayerDistance)
    end
  end
end

function c_UMG_NavigationTrack_EnemyMark:UpdateMonsterNavIconAnima(IsAttacking, WaringType)
  if WaringType == self.WaringType then
    return
  end
  if WaringType == UE.ESPAttackWarningType.AttackWarningYellow then
    self:StopAnimation("Skill_Red_Loop")
    self:StopAnimation("Skill_Normal_Loop")
    self:PlayAnimation("Skill_Yellow_Loop", 0, 0)
  elseif WaringType == UE.ESPAttackWarningType.AttackWarningRed then
    self:StopAnimation("Skill_Normal_Loop")
    self:StopAnimation("Skill_Yellow_Loop")
    self:PlayAnimation("Skill_Red_Loop", 0, 0)
  else
    self:StopAnimation("Skill_Red_Loop")
    self:StopAnimation("Skill_Yellow_Loop")
    self:PlayAnimation("Skill_Normal_Loop", 0, 0)
  end
  self.WaringType = WaringType
  self.IsMonsterAttacking = IsAttacking
end

return c_UMG_NavigationTrack_EnemyMark
