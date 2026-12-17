package xyz.hydar.bmc;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.concurrent.ThreadLocalRandom;
import java.util.stream.IntStream;
import java.util.stream.Stream;
import java.util.zip.CRC32;

import org.json.JSONObject;

public class Wof{
	static record Reward(int id, int w, int w1, int a1, int w2, int a2, int w3, int a3) {
		public Reward(int id, int w, int a){
			this(id, w,1,a,0,0);
		}
		public Reward(int id, int w, int w1, int a1, int w2, int a2){
			this(id, w,w1,a1,w2,a2,0,0);
		}
		public Roll amount(Random rng) {
			double roll = rng.nextDouble(w1+w2+w3);
			return new Roll(this, roll<=w1?a1:roll<=w2?a2:a3);
		}
		/*public int getAmount(long seed) {
			return 
		}*/
		
	}

	static record Roll(Reward r, int amount) {
	}
	// int[] catWeights
	// String[] cats
	List<Reward> categories = 
			List.of(
				new Reward(1, 20, 25,60, 50,30, 100,10),// mm
				new Reward(4, 10, 3,60, 5,30, 10,10),//nkc
				new Reward(5, 10, 50,80, 100,20),//st
				new Reward(6, 10, 10,80, 25,20),// meds
				new Reward(8, 2, 200),//mm+meds (meds=mm/8)
				new Reward(10, 20, 1,95, 2,5),//s4
				new Reward(11, 20, 5,60, 10,30, 20,10),// bs
				new Reward(12, 10, 1,80, 2,20)//boxes
				//"prizetext_13", new Reward(2, 1)//boxes2
			);
	final Reward NKC = categories.stream().filter(x->x.id()==4).findFirst().orElseThrow();
	final int totalWeight = categories.stream().mapToInt(Reward::w).sum();
	//use this to fill the wheel and to get 10x to pity nkcoin
	public Roll getReward(long userID, int level) {
		Set<Reward> categories = new HashSet<>();
		var rng = new Random(userID * 63 + level);
		if(level%10==0 && 
				IntStream.range(level-9, level).noneMatch(x->getReward(userID,x).r().id()!=4))
			return NKC.amount(rng);
		double roll=rng.nextDouble(totalWeight);
		for(var reward: categories)
			if((roll -= reward.w()) <= 0)
				return reward.amount(rng);
		throw new IllegalStateException("roll too low");
	}
	public List<Roll> get4Rewards(String userID, int level){
		long uid = Long.parseLong(userID);
		Roll[] rolls = new Roll[4];
		var rng = ThreadLocalRandom.current();
		int i=0;
		do {
			Arrays.setAll(rolls, x->getReward(rng.nextLong(), level));
		}while(i<100 && Arrays.stream(rolls).map(Roll::r).distinct().count() < 4);
		rolls[rng.nextInt(4)] = getReward(uid, level);
		return List.of(rolls);
	}
	public JSONObject getWheel(String userID) {
		return new JSONObject();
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