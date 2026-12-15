local lc_B_LCGRandom = {}

function lc_B_LCGRandom:OnConstruct(Seed)
  self.seed = Seed or os.time()
  self.Perturbation = 1103515245
  self.MaxmunInteger = 2147483647
end

function lc_B_LCGRandom:_Next()
  self.seed = (self.Perturbation * self.seed + 12345) % self.MaxmunInteger
  return self.seed
end

function lc_B_LCGRandom:random()
  return self:_Next() / self.MaxmunInteger
end

function lc_B_LCGRandom:randomInt(min, max)
  if not max then
    max = min
    min = 1
  end
  return math.floor(self:random() * (max - min + 1)) + min
end

return lc_B_LCGRandom
