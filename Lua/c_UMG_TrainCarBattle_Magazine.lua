local c_UMG_TrainCarBattle_Magazine = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TrainCarBattle_Magazine:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Bullet01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet03_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet04_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet05_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet06_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet01_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet01_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet02_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet02_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet03_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet03_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet04_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet04_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet05_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet05_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet06_Img_Bullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bullet06_Img_DeadEyeBullet_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self.ParentSubModule.SubSystems.TrainCarBattleUISystem
  self.OnShootTypeChangedHandle = self.UISystem:RegisterOnShootTypeChanged(self, self.OnShootTypeChanged)
  self.OnDeadEyeChangedHandle = self.UISystem:RegisterOnDeadEyeChanged(self, self.OnDeadEyeChanged)
  self.AmmoCount = 0
  self.CurRotate = 0
  self.IsRotating = false
  self.RotatedTime = 0
  self.bFisrtIn = true
end

function c_UMG_TrainCarBattle_Magazine:OnUnInitialize()
  if self.OnShootTypeChangedHandle then
    self.UISystem:UnRegisterOnShootTypeChanged(self.OnShootTypeChangedHandle)
    self.OnShootTypeChangedHandle = nil
  end
  if self.OnDeadEyeChangedHandle then
    self.UISystem:UnRegisterOnDeadEyeChanged(self.OnDeadEyeChangedHandle)
    self.OnDeadEyeChangedHandle = nil
  end
end

function c_UMG_TrainCarBattle_Magazine:OnShow()
  self:InitMagazineInfo()
end

function c_UMG_TrainCarBattle_Magazine:OnHidden()
end

function c_UMG_TrainCarBattle_Magazine:OnShootTypeChanged(ShootType)
end

function c_UMG_TrainCarBattle_Magazine:OnDeadEyeChanged(bDeadEye)
  if bDeadEye then
    self:StopAnimation("Death_Out")
    self:PlayAnimation("Death_In")
    for i = 1, 6 do
      self:SetWidgetLuaBindingValue(table.concat({
        "Bullet0",
        i,
        "_Img_Bullet_Visibility"
      }), UE.ESlateVisibility.Collapsed)
      self:SetWidgetLuaBindingValue(table.concat({
        "Bullet0",
        i,
        "_Img_DeadEyeBullet_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    self:StopAnimation("Death_In")
    self:PlayAnimation("Death_Out")
    for i = 1, 6 do
      self:SetWidgetLuaBindingValue(table.concat({
        "Bullet0",
        i,
        "_Img_Bullet_Visibility"
      }), UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingValue(table.concat({
        "Bullet0",
        i,
        "_Img_DeadEyeBullet_Visibility"
      }), UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_TrainCarBattle_Magazine:InitMagazineInfo()
  self.AmmoCount = self.UISystem:GetCurAmmoCount()
  for i = 1, 6 do
    local Index = (i + math.tointeger(self.CurRotate) // 60 - 1) % 6 + 1
    _SP.Logger.LogFormat("c_UMG_TrainCarBattle_Magazine:InitMagazineInfo i =%s, Index = %s, curRotate = %s", i, Index, self.CurRotate)
    if i <= self.AmmoCount then
      self:PlayAnimationWithCallback(self.WidgetBP["Bullet0" .. Index], "Bullet_Reload")
    end
  end
  if 0 == self.AmmoCount then
    local AnimTime = self.WidgetBP.Empty_Switch:GetEndTime() - 0.01
    self:PlayAnimation("Empty_Switch", AnimTime)
  else
    local AnimTime = self.WidgetBP.Normal_Switch:GetEndTime() - 0.01
    self:PlayAnimation("Normal_Switch", AnimTime)
  end
end

function c_UMG_TrainCarBattle_Magazine:UpdateMagazineInfoByTick(AmmoCount, deltaTime)
  if self.IsPlayingShootAnim then
    return false
  end
  if self.IsRotating then
    if deltaTime then
      self:LerpAmmoAnim(deltaTime)
    end
    return false
  end
  if AmmoCount < self.AmmoCount then
    _SP.Logger.LogFormat("c_UMG_TrainCarBattle_Magazine:UpdateMagazineInfoByTick Shoot self.AmmoCount =%s, AmmoCount = %s", self.AmmoCount, AmmoCount)
    local CylinderWidget = self.WidgetBP.CanvasPanel_Cylinder
    if CylinderWidget then
      self.CurRotate = CylinderWidget:GetRenderTransformAngle()
      for i = 1, 6 do
        local Index = (i + math.tointeger(self.CurRotate) // 60 - 1) % 6 + 1
        _SP.Logger.LogFormat("c_UMG_TrainCarBattle_Magazine:UpdateMagazineInfoByTick Shoot i =%s, Index = %s, curRotate = %s", i, Index, self.CurRotate)
        if 1 == i then
          self:PlayAnimationWithCallback(self.WidgetBP["Bullet0" .. Index], "Bullet_deplete", self.FinishShoot, {Index, AmmoCount})
          self.IsPlayingShootAnim = true
        else
        end
      end
    end
  elseif AmmoCount > self.AmmoCount then
    _SP.Logger.LogFormat("c_UMG_TrainCarBattle_Magazine:UpdateMagazineInfoByTick Reload self.AmmoCount =%s, AmmoCount = %s", self.AmmoCount, AmmoCount)
    local CylinderWidget = self.WidgetBP.CanvasPanel_Cylinder
    if CylinderWidget then
      self.CurRotate = CylinderWidget:GetRenderTransformAngle()
      for i = 1, 6 do
        local Index = (i + math.tointeger(self.CurRotate) // 60 - 1) % 6 + 1
        _SP.Logger.LogFormat("c_UMG_TrainCarBattle_Magazine:UpdateMagazineInfoByTick Reload i =%s, Index = %s, curRotate = %s", i, Index, self.CurRotate)
        if i == AmmoCount then
          self:PlayAnimationWithCallback(self.WidgetBP["Bullet0" .. Index], "Bullet_Reload")
        end
      end
    end
    self.AmmoCount = AmmoCount
    self.IsRotating = false
    self.RotatedTime = 0
    if self.AmmoCount == self.UISystem.MaxBulletNum then
      self:PlayAnimation("Normal_Switch")
    end
  end
  if deltaTime then
    self:LerpAmmoAnim(deltaTime)
  end
  return true
end

function c_UMG_TrainCarBattle_Magazine:LerpAmmoAnim(deltaTime)
  if not self.IsRotating then
    return
  end
  if not self.WidgetBP.Curve_MagazineRoll then
    return
  end
  local RollCurve = self.WidgetBP.Curve_MagazineRoll
  local CylinderWidget = self.WidgetBP.CanvasPanel_Cylinder
  local MinTime, MaxTime = RollCurve:GetTimeRange()
  self.RotatedTime = self.RotatedTime + deltaTime
  if MaxTime >= self.RotatedTime then
    local RollValue = RollCurve:GetFloatValue(self.RotatedTime)
    if CylinderWidget then
      CylinderWidget:SetRenderTransformAngle(self.CurRotate + RollValue * 60)
    end
  else
    if CylinderWidget then
      CylinderWidget:SetRenderTransformAngle(self.CurRotate + 60)
    end
    self.IsRotating = false
    self.RotatedTime = 0
    self.CurRotate = self.CurRotate + 60
  end
end

function c_UMG_TrainCarBattle_Magazine:FinishShoot(Index, AmmoCount)
  self.IsPlayingShootAnim = false
  self.AmmoCount = AmmoCount
  self.IsRotating = true
  self.RotatedTime = 0
  if 0 == self.AmmoCount then
    self:PlayAnimation("Empty_Switch")
  end
end

function c_UMG_TrainCarBattle_Magazine:PlayAnimationWithCallback(curWidget, AnimName, CallbackFunc, CallbackParams)
  local Args = {
    WidgetBP = curWidget,
    AnimationName = AnimName,
    AnimationParams = {
      StartAtTime = 0,
      NumLoopsToPlay = 1,
      PlayMode = 0,
      RestoreState = false
    },
    LuaObject = self,
    Callback = CallbackFunc,
    CallbackParams = CallbackParams
  }
  self:PlayUserWidgetAnimation_ReceiveEndByTimer(Args)
end

return c_UMG_TrainCarBattle_Magazine
