const { onSchedule } = require("firebase-functions/v2/scheduler");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

// City ka topic naam (NotificationService ke naam se MATCH hona chahiye)
const topicOf = (city) => city.toLowerCase().replace(/[^a-z0-9]/g, "_");

async function getCoords(city) {
  const url = `https://geocoding-api.open-meteo.com/v1/search?name=${encodeURIComponent(city)}&count=1`;
  const res = await fetch(url);
  const json = await res.json();
  const r = json.results && json.results[0];
  return r ? { lat: r.latitude, lon: r.longitude } : null;
}

async function getForecast({ lat, lon }) {
  const url =
    `https://api.open-meteo.com/v1/forecast?latitude=${lat}&longitude=${lon}` +
    `&daily=precipitation_sum,temperature_2m_max,wind_speed_10m_max` +
    `&forecast_days=2&timezone=auto`;
  const res = await fetch(url);
  const json = await res.json();
  return json.daily;
}

// Khatre ke rules (apni marzi se thresholds badal sakte hain)
function buildAlerts(city, d) {
  const rain = Math.max(...d.precipitation_sum);
  const temp = Math.max(...d.temperature_2m_max);
  const wind = Math.max(...d.wind_speed_10m_max);
  const alerts = [];

  if (rain >= 10) {
    alerts.push({
      type: "heavy_rain",
      title: "Weather Alert",
      body: `Heavy rain expected in ${city} (${rain.toFixed(0)} mm). Spray na karein aur paani nikasi check karein.`,
    });
  }
  if (temp >= 42) {
    alerts.push({
      type: "heatwave",
      title: "Weather Alert",
      body: `Garmi ki lehar in ${city} (${temp.toFixed(0)}°C). Fasal ko sinchai dein.`,
    });
  }
  if (temp <= 2) {
    alerts.push({
      type: "frost",
      title: "Weather Alert",
      body: `Pala (frost) ka khatra in ${city} (${temp.toFixed(0)}°C). Fasal ko dhaanpein.`,
    });
  }
  if (wind >= 50) {
    alerts.push({
      type: "strong_wind",
      title: "Weather Alert",
      body: `Tez hawa expected in ${city} (${wind.toFixed(0)} km/h). Tunnels aur fasal mehfooz karein.`,
    });
  }
  return alerts;
}

exports.weatherAlerts = onSchedule(
  { schedule: "every 3 hours", timeZone: "Asia/Karachi" },
  async () => {
    // Users ke saare cities (duplicate nikaal kar)
    const usersSnap = await db.collection("users").get();
    const cities = new Set();
    usersSnap.forEach((doc) => {
      const c = (doc.data().city || "").trim();
      if (c) cities.add(c);
    });

    const today = new Date().toISOString().slice(0, 10);

    for (const city of cities) {
      try {
        const coords = await getCoords(city);
        if (!coords) continue;
        const daily = await getForecast(coords);
        const alerts = buildAlerts(city, daily);

        for (const a of alerts) {
          // Ek din mein ek type ka ek hi alert (duplicate se bachao)
          const id = `${topicOf(city)}_${a.type}_${today}`;
          const ref = db.collection("alerts").doc(id);
          if ((await ref.get()).exists) continue;

          await ref.set({
            city,
            type: "weather",
            title: a.title,
            body: a.body,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });

          await admin.messaging().send({
            topic: topicOf(city),
            notification: { title: a.title, body: a.body },
          });
        }
      } catch (e) {
        console.error(`City ${city} fail:`, e);
      }
    }
  }
);