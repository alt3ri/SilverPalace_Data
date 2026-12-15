local c_UMG_TrainCarBattle_Crosshair = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrainCarBattle_Crosshair:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CrosshairBg01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg01_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg01_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg02_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg02_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg03_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg03_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg04_CanvasPanel_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CrosshairBg04_CanvasPanel_Kill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self.ParentSubModule.SubSystems.TrainCarBattleUISystem
  self.OnShootTypeChangedHandle = self.UISystem:RegisterOnShootTypeChanged(self, self.OnShootTypeChanged)
  self.OnDeadEyeChangedHandle = self.UISystem:RegisterOnDeadEyeChanged(self, self.OnDeadEyeChanged)
  self.IsAimAtEnemy = false
  self.AimPos = 0
  self.HitStateList = {
    [1] = {
      WidgetName = "CrosshairBg01",
      State = "Idle"
    },
    [2] = {
      WidgetName = "CrosshairBg02",
      State = "Idle"
    },
    [3] = {
      WidgetName = "CrosshairBg03",
      State = "Idle"
    },
    [4] = {
      WidgetName = "CrosshairBg04",
      State = "Idle"
    }
  }
  self.HitStateIndex = 1
  self.KillIDs = self.WidgetBP.KillIDs or {
    1611,
    5316,
    4427,
    4429
  }
  self.AimTime = self.WidgetBP.AimTime or 0.2
  self.AimOffset = self.WidgetBP.AimOffset or 17
end

function c_UMG_TrainCarBattle_Crosshair:OnUnInitialize()
  if self.OnShootTypeChangedHandle then
    self.UISystem:UnRegisterOnShootTypeChanged(self.OnShootTypeChangedHandle)
    self.OnShootTypeChangedHandle = nil
  end
  if self.OnDeadEyeChangedHandle then
    self.UISystem:UnRegisterOnDeadEyeChanged(self.OnDeadEyeChangedHandle)
    self.OnDeadEyeChangedHandle = nil
  end
end

function c_UMG_TrainCarBattle_Crosshair:OnShow()
  _SP.Logger.LogFormat("c_UMG_TrainCarBattle_Crosshair:OnShow")
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return
  end
  CharacterInfo:SetWeaponCrosshairOpenState(true)
end

function c_UMG_TrainCarBattle_Crosshair:OnHidden()
  _SP.Logger.LogFormat("c_UMG_TrainCarBattle_Crosshair:OnHidden")
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if not CharacterInfo then
    return
  end
  CharacterInfo:SetWeaponCrosshairOpenState(false)
end

function c_UMG_TrainCarBattle_Crosshair:OnShootTypeChanged(ShootType)
end

function c_UMG_TrainCarBattle_Crosshair:OnDeadEyeChanged(bDeadEye)
end

function c_UMG_TrainCarBattle_Crosshair:UpdateCrosshairInfoByTick(CharacterInfo, deltaTime)
  local bHas, IsStrafeMode = CharacterInfo:GetStrafeMode_CPP()
  if bHas then
    self:SetAimState(bHas, IsStrafeMode, deltaTime)
  end
  local hasSpreadAngle, SpreadAngle = CharacterInfo:GetCurrentWeaponCrosshairSpreadAngle_CPP()
  if hasSpreadAngle and 0 ~= SpreadAngle then
    self:SetCrosshairTranslation(SpreadAngle)
  end
  local IsAimAtEnemy = CharacterInfo:IsCurrentWeaponAimAtEnemy_CPP()
  if self.IsAimAtEnemy ~= IsAimAtEnemy then
    self:ShowCrosshairAimAtEnemy(IsAimAtEnemy)
    self.IsAimAtEnemy = IsAimAtEnemy
  end
  local bHas, KillAttackIDList = CharacterInfo:GetCurrentCharacterKillAttackIDList()
  local IsKill = bHas and self:CheckKillAttack(KillAttackIDList) or false
  local IsHit = CharacterInfo:IsCurrentWeaponHitEnemy_CPP()
  self:ShowCrosshairHit(IsHit, IsKill)
end

function c_UMG_TrainCarBattle_Crosshair:FakeKillInfo(deltaTime)
  self.FakeKillTime = self.FakeKillTime or 0
  self.FakeKillTime = self.FakeKillTime + deltaTime
  if self.FakeKillTime > 0.3 then
    self.FakeKillTime = 0
    return true
  end
  return false
end

function c_UMG_TrainCarBattle_Crosshair:FakeHitInfo(deltaTime)
  self.FakeHitTime = self.FakeHitTime or 0
  self.FakeHitTime = self.FakeHitTime + deltaTime
  if self.FakeHitTime > 0.2 then
    self.FakeHitTime = 0
    return true
  end
  return false
end

function c_UMG_TrainCarBattle_Crosshair:SetAimState(bHas, IsStrafeMode, deltaTime)
  if bHas and IsStrafeMode then
    self.AimPos = self.AimPos + self.AimOffset * deltaTime / self.AimTime
    self.AimPos = math.min(self.AimPos, self.AimOffset)
  else
    self.AimPos = self.AimPos - self.AimOffset * deltaTime / self.AimTime
    self.AimPos = math.max(self.AimPos, 0)
  end
end

function c_UMG_TrainCarBattle_Crosshair:SetCrosshairTranslation(TempVal)
  local param1 = 50 - TempVal
  if self.AimPos then
    param1 = param1 + self.AimPos
  end
  local param2 = -1 * param1
  self.WidgetBP.Img_Line01:SetRenderTranslation(UE.FVector2D(0, param1))
  self.WidgetBP.Img_Line02:SetRenderTranslation(UE.FVector2D(param2, 0))
  self.WidgetBP.Img_Line03:SetRenderTranslation(UE.FVector2D(0, param2))
  self.WidgetBP.Img_Line04:SetRenderTranslation(UE.FVector2D(param1, 0))
end

function c_UMG_TrainCarBattle_Crosshair:CheckKillAttack(KillAttackIDList)
  KillAttackIDList = _SP.TypeConversion.toLuaTArray(KillAttackIDList)
  if #KillAttackIDList > 0 then
    for k, v in ipairs(KillAttackIDList) do
      for _, killID in pairs(self.KillIDs) do
        if v == killID then
          return true
        end
      end
    end
  end
  return false
end

function c_UMG_TrainCarBattle_Crosshair:ShowCrosshairAimAtEnemy(IsAim)
  local Color = IsAim and self.WidgetBP.ImgColor[2] or self.WidgetBP.ImgColor[1]
  self.WidgetBP.Img_Crosshair:SetColorAndOpacity(Color)
  self.WidgetBP.Img_Line01:SetColorAndOpacity(Color)
  self.WidgetBP.Img_Line02:SetColorAndOpacity(Color)
  self.WidgetBP.Img_Line03:SetColorAndOpacity(Color)
  self.WidgetBP.Img_Line04:SetColorAndOpacity(Color)
end

function c_UMG_TrainCarBattle_Crosshair:ShowCrosshairHit(IsHit, IsKill)
  if IsKill then
    self:ShowHitByQueue("Kill")
  elseif IsHit then
    self:ShowHitByQueue("Hit")
  end
end

function c_UMG_TrainCarBattle_Crosshair:ShowHitByQueue(State)
  local CurHitState = self.HitStateList[self.HitStateIndex]
  local CurWidget = self.WidgetBP[CurHitState.WidgetName]
  if "Kill" == State then
    self:SetWidgetLuaBindingValue(table.concat({
      "CrosshairBg0",
      self.HitStateIndex,
      "_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue(table.concat({
      "CrosshairBg0",
      self.HitStateIndex,
      "_CanvasPanel_Hit_Visibility"
    }), UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue(table.concat({
      "CrosshairBg0",
      self.HitStateIndex,
      "_CanvasPanel_Kill_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    CurWidget:StopAnimation(CurWidget.Hit_In)
    CurWidget:PlayAnimation(CurWidget.Kill_In)
  elseif "Hit" == State then
    self:SetWidgetLuaBindingValue(table.concat({
      "CrosshairBg0",
      self.HitStateIndex,
      "_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue(table.concat({
      "CrosshairBg0",
      self.HitStateIndex,
      "_CanvasPanel_Kill_Visibility"
    }), UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue(table.concat({
      "CrosshairBg0",
      self.HitStateIndex,
      "_CanvasPanel_Hit_Visibility"
    }), UE.ESlateVisibility.SelfHitTestInvisible)
    CurWidget:StopAnimation(CurWidget.Kill_In)
    CurWidget:PlayAnimation(CurWidget.Hit_In)
  end
  CurHitState.State = State
  self.HitStateIndex = self.HitStateIndex % 4 + 1
end

return c_UMG_TrainCarBattle_Crosshair
