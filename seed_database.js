import { createClient } from '@supabase/supabase-js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Read Supabase creds from environment or .env file
const SUPABASE_URL = process.env.VITE_SUPABASE_URL || 'https://njbddsyqporqdhezpuoh.supabase.co';
const SUPABASE_KEY = process.env.VITE_SUPABASE_PUBLISHABLE_KEY || 'sb_publishable_oxo0JqiTSA00_-ENGrnMjw_hx--XOZX';

const supabase = createClient(SUPABASE_URL, SUPABASE_KEY);

async function seedDatabase() {
  console.log('🚀 Starting PROJECT-TEMPORARY Supabase Seeding Process...');

  try {
    // 1. Seed Alliances
    const alliancesPath = path.join(__dirname, '../frontend/src/Data/alliances.json');
    if (fs.existsSync(alliancesPath)) {
      const alliances = JSON.parse(fs.readFileSync(alliancesPath, 'utf8'));
      console.log(`📦 Seeding ${alliances.length} Luxury Alliances...`);
      const { data, error } = await supabase.from('alliances').upsert(alliances, { onConflict: 'id' });
      if (error) console.error('❌ Error seeding alliances:', error.message);
      else console.log('✅ Alliances seeded successfully!');
    }

    // 2. Seed Luxury Cars
    const luxuryPath = path.join(__dirname, '../frontend/src/Data/luxury.json');
    if (fs.existsSync(luxuryPath)) {
      const luxury = JSON.parse(fs.readFileSync(luxuryPath, 'utf8'));
      console.log(`🏎️ Seeding ${luxury.length} Luxury Vehicles...`);
      const payload = luxury.map(item => ({
        id: item.id,
        title: item.title,
        brand: item.brand,
        model: item.model,
        year: item.year || 2026,
        category: item.category,
        price: item.price,
        price_type: item.priceType,
        location: item.location,
        short_description: item.shortDescription,
        description: item.description,
        thumbnail: item.thumbnail,
        images: item.images,
        specs: item.specs,
        rating: item.rating,
        is_available: item.isAvailable
      }));
      const { error } = await supabase.from('luxury_vehicles').upsert(payload, { onConflict: 'id' });
      if (error) console.error('❌ Error seeding luxury vehicles:', error.message);
      else console.log('✅ Luxury vehicles seeded successfully!');
    }

    // 3. Seed Real Estate
    const realEstatePath = path.join(__dirname, '../frontend/src/Data/realEstate.json');
    if (fs.existsSync(realEstatePath)) {
      const realEstate = JSON.parse(fs.readFileSync(realEstatePath, 'utf8'));
      console.log(`🏛️ Seeding ${realEstate.length} Real Estate Properties...`);
      const payload = realEstate.map(item => ({
        id: item.id,
        title: item.title,
        category: item.category,
        price: item.price,
        location: item.location,
        bedrooms: item.bedrooms,
        bathrooms: item.bathrooms,
        sqft: item.sqft,
        short_description: item.shortDescription,
        description: item.description,
        thumbnail: item.thumbnail,
        images: item.images,
        features: item.features,
        rating: item.rating,
        is_available: item.isAvailable
      }));
      const { error } = await supabase.from('real_estate').upsert(payload, { onConflict: 'id' });
      if (error) console.error('❌ Error seeding real estate:', error.message);
      else console.log('✅ Real estate seeded successfully!');
    }

    // 4. Seed Vacation Bookings
    const bookingPath = path.join(__dirname, '../frontend/src/Data/booking.json');
    if (fs.existsSync(bookingPath)) {
      const bookings = JSON.parse(fs.readFileSync(bookingPath, 'utf8'));
      console.log(`🏝️ Seeding ${bookings.length} Vacation Bookings...`);
      const payload = bookings.map(item => ({
        id: item.id,
        title: item.title,
        category: item.category,
        price: item.price,
        price_type: item.priceType,
        location: item.location,
        short_description: item.shortDescription,
        description: item.description,
        thumbnail: item.thumbnail,
        images: item.images,
        amenities: item.amenities,
        rating: item.rating,
        is_available: item.isAvailable
      }));
      const { error } = await supabase.from('vacation_bookings').upsert(payload, { onConflict: 'id' });
      if (error) console.error('❌ Error seeding vacation bookings:', error.message);
      else console.log('✅ Vacation bookings seeded successfully!');
    }

    console.log('🎉 Seeding completed!');
  } catch (err) {
    console.error('❌ Seeding failed with exception:', err);
  }
}

seedDatabase();
