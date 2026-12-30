package xyz.hydar.bmc;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.concurrent.ThreadLocalRandom;
import java.util.random.RandomGenerator;
import java.util.random.RandomGeneratorFactory;
import java.util.stream.IntStream;

import org.json.JSONArray;
import org.json.JSONObject;

public class Wof{
	static final int MM=1, NKC=4,SASTD=5,MEDS=6,MMMEDS=8,S4C=10,BS=11,BOX1=12,BOX2=13;
	static record Reward(int id, int w, int a1, int w1, int a2, int w2, int a3, int w3) {
		public Reward(int id, int w, int a){
			this(id, w,a,1,0,0);
		}
		public Reward(int id, int w, int a1, int w1, int a2, int w2){
			this(id, w,a1,w1,a2,w2,0,0);
		}
		public Roll amount(RandomGenerator rng, int level, boolean win) {
			double roll = rng.nextDouble(w1+w2+w3);
			return new Roll(this, levelMult(level) * (roll<=w1?a1:roll<=w1+w2?a2:a3), win);
		}
		public static int levelMult(int level) {
			return level<=5 ? 2: level<=10 ? 3 : level<=20 ? 4 : level<=30 ? 5 :
				level<=50 ? 6 : 7;
		}
		/*public int getAmount(long seed) {
			return 
		}*/
		
	}

	static record Roll(Reward r, int amount, boolean win) {
		public JSONObject toJSON() {
			boolean irid = r.id() == BOX1 && amount%99==0 && amount>0;
			return new JSONObject(3)
					.put("winning", win?1:0)
					.put("textenum", "prizetext_"+(r.id()+(irid?1:0)))
					.put("value", 
							switch(r.id()) {
								case MMMEDS->List.of(amount, amount/8);
								case BOX1-> List.of(irid ? amount/99 : amount);
								default->List.of(amount);
							}
						);
		}
	}
	// int[] catWeights
	// String[] cats
	static List<Reward> categories = 
			List.of(
				new Reward(MM, 20, 25,60, 50,30, 100,10),// mm
				new Reward(NKC, 10, 3,60, 5,30, 10,10),//nkc
				new Reward(SASTD, 10, 50,80, 100,20),//st
				new Reward(MEDS, 10, 10,80, 25,20),// meds
				new Reward(MMMEDS, 2, 200),//mm+meds (meds=mm/8)
				new Reward(S4C, 19, 1,80, 2,20),//s4
				new Reward(BS, 20, 5,60, 10,30, 20,10),// bs
				new Reward(BOX1, 9, 1,80, 99,20)//boxes
				//"prizetext_13", new Reward(2, 1)//boxes2
			);
	final static Reward NKCReward = categories.stream().filter(x->x.id()==4).findFirst().orElseThrow();
	//use this to fill the wheel and to get 10x to pity nkc
	public static Roll getReward(List<Reward> categories, long userID, int level, boolean win) {
		var rng = RandomGeneratorFactory.of("L32X64MixRandom").create(userID * 63 + level);
		if(win && level%10==1 && 
				IntStream.range(level-9, level)
					.noneMatch(x->getReward(categories, userID,x,false).r().id()==NKC)
				) {
			return NKCReward.amount(rng, level, win);
		}
		int totalWeight = categories.stream().mapToInt(Reward::w).sum();
		double roll=rng.nextDouble(totalWeight);
		for(var reward: categories) {
			if((roll -= reward.w()) <= 0)
				return reward.amount(rng, level, win);
		}
		throw new IllegalStateException("roll too low");
	}
	public static List<Roll> get4Rewards(String userID, int level){
		long uid = Long.parseLong(userID);
		Roll[] rolls = new Roll[4];
		var rng = ThreadLocalRandom.current();
		var cats = new ArrayList<>(categories);
		var reward = getReward(cats, uid, level, true);
		cats.remove(reward.r());
		Arrays.setAll(rolls, x->{
			var r=getReward(cats, rng.nextLong(), level, false);
			cats.remove(r.r());
			return r;
		});
		rolls[rng.nextInt(4)] = reward;
		return List.of(rolls);
	}
	public static String claimReward(String userID, int level) {
		//increment wof counter
		//switch on ID to add reward
		Roll[] roll = {null};
		int[] ids = {-1};
		Profile.update(userID, x->{
			int realLevel = Profile.getLevel(x.optInt("ap")); int nextWof = x.optInt("wof",2);
			if(realLevel < nextWof || nextWof != level)return x;
			roll[0] = getReward(categories, Long.parseLong(userID), nextWof, true);
			ids[0] = roll[0].r().id;
			x.put("wof", x.optInt("wof",2)+1);
			var cur = x.getJSONObject("currencies");
			switch(ids[0]) {
				case NKC: x.put("hcoins", x.optInt("hcoins") + roll[0].amount());break;
				case MM: cur.put("BTD5", cur.optInt("BTD5") + roll[0].amount());break;
				case BS: cur.put("MonkeyCity", cur.optInt("MonkeyCity") + roll[0].amount());break;
				case MEDS: cur.put("Battles", cur.optInt("Battles") + roll[0].amount());break;
				case MMMEDS: cur.put("Battles", cur.optInt("Battles") + roll[0].amount()/8)
						.put("BTD5", cur.optInt("BTD5") + roll[0].amount());
				break;
				case SASTD: cur.put("SAS TD", cur.optInt("SAS TD") + roll[0].amount());break;
			};
			return x;
		});
		int id = ids[0];
		if(id<0)
			return null;
		if(id == S4C || id == BOX1) {
			Profile.updateSave(userID, "SAS4", x->{
				var inv = x.optJSONObject("inventory", new JSONObject());
				if(id==S4C)inv.put("623", inv.optInt("623") + roll[0].amount());
				else{
					String sku = roll[0].amount() >= 99 ? "609" : "607";
					inv.put(sku, inv.optInt(sku) + 1);
				}
				return x.put("inventory",inv);
			});
		}
		// get the next wheel in order based on wof counter (send correct msg if no avail)
		// format correctly
		return "\"Viewed successfully\"";
	}
	public static JSONObject getWheel(String userID) {
		var user = Profile.get(userID);
		int level = Profile.getLevel(user.optInt("ap")); int nextWof = user.optInt("wof",2);
		var levels = new JSONArray();
		for(int i=nextWof; i<=level; i++) {
			var rolls = get4Rewards(userID, i);
			var rollsJSON = new JSONArray(rolls.stream().map(Roll::toJSON).toList());
			levels.put(new JSONObject(3)
					.put("order", i)
					.put("checksum","hydar")
					.put("prizes", rollsJSON));
		}
		// get the next wheel in order based on wof counter (send correct msg if no avail)
		// format correctly
		return new JSONObject(2)
			.put("levels",levels)
			.put("video",List.of());
	}
	/*
	 * {
      "order": 38,
      "checksum": "example_checksum",
      "prizes": [
        {
          "winning": 0,
          "textenum": "prizetext_1",
          "value": [150]
        },
        {
          "winning": 1,
          "textenum": "prizetext_11",
          "value": [30]
        },
        {
          "winning": 0,
          "textenum": "prizetext_13",
          "value": [6]
        },
        {
          "winning": 0,
          "textenum": "prizetext_8",
          "value": [1200, 150]
        }
      ]
    }
  ],
  "video": []
}
	 */
					
	public String getReward() {
		return null;
	}
}