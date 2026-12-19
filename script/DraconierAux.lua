--Shared Draconier searches, revival and Summon restrictions.
Draconier=Draconier or {}
Draconier.SET=0x9992
Draconier.SUMMONER=0x9993

function Draconier.IsVisible(c)
	return not c:IsLocation(LOCATION_EXTRA) or c:IsFaceup()
end
function Draconier.AttributeSearchFilter(c,attribute)
	return c:IsAttribute(attribute) and c:IsRace(RACE_DRAGON) and c:IsSetCard(Draconier.SET)
		and c:IsType(TYPE_PENDULUM) and Draconier.IsVisible(c) and c:IsAbleToHand()
end
function Draconier.SetAttributeSearch(e,attribute)
	e:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e:SetLabel(attribute)
	e:SetTarget(Draconier.SearchTarget)
	e:SetOperation(Draconier.SearchOperation)
end
local search_locations=LOCATION_DECK|LOCATION_EXTRA
function Draconier.SearchTarget(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Draconier.AttributeSearchFilter,tp,search_locations,0,1,nil,e:GetLabel()) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,search_locations)
end
function Draconier.SearchOperation(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,Draconier.AttributeSearchFilter,tp,search_locations,0,1,1,nil,e:GetLabel())
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		Duel.ConfirmCards(1-tp,g)
	end
end

function Draconier.HasSummonZone(c,tp)
	if c:IsLocation(LOCATION_EXTRA) then
		return Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
	end
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
end
function Draconier.RevivalFilter(c,e,tp)
	return c:IsLevel(6) and c:IsAttribute(e:GetLabel()) and c:IsSetCard(Draconier.SET)
		and c:IsType(TYPE_PENDULUM) and Draconier.IsVisible(c) and Draconier.HasSummonZone(c,tp)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
local revival_locations=LOCATION_GRAVE|LOCATION_EXTRA
function Draconier.RevivalTarget(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(Draconier.RevivalFilter,tp,revival_locations,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,revival_locations)
end
function Draconier.RevivalOperation(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Draconier.RevivalFilter),tp,revival_locations,0,1,1,nil,e,tp)
	if #g>0 then Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
end
function Draconier.AddGraveRevival(c,id,description,attribute)
	local e=Effect.CreateEffect(c)
	e:SetDescription(aux.Stringid(id,description))
	e:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e:SetProperty(EFFECT_FLAG_DELAY)
	e:SetCode(EVENT_TO_GRAVE)
	e:SetCountLimit(1,id)
	e:SetLabel(attribute)
	e:SetCondition(function(e) return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) end)
	e:SetTarget(Draconier.RevivalTarget)
	e:SetOperation(Draconier.RevivalOperation)
	c:RegisterEffect(e)
end

function Draconier.RestrictSummons(e,tp)
	local lock=Effect.CreateEffect(e:GetHandler())
	lock:SetType(EFFECT_TYPE_FIELD)
	lock:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	lock:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	lock:SetTargetRange(1,0)
	lock:SetTarget(function(_,c) return not c:IsSetCard(Draconier.SET) end)
	lock:SetReset(RESET_PHASE|PHASE_END)
	Duel.RegisterEffect(lock,tp)
end

