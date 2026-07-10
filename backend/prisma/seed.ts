import { PrismaClient } from '@prisma/client';
import { PrismaPg } from '@prisma/adapter-pg';
import 'dotenv/config';

const prisma = new PrismaClient({
  adapter: new PrismaPg({ connectionString: process.env.DATABASE_URL }),
});

const ACTIVITIES = [
  {
    id: '5be926cd-42a9-479d-857c-8ece2a70a8fb',
    title: "Randonnée au Parc de la Tête d'Or",
    category: 'nature' as const,
    location: 'Lyon 6e',
    distanceKm: 1.2,
    price: 0,
    duration: '1h30',
    description:
      'Une boucle tranquille autour du lac, entre pelouses et roseraie. Parfait pour décompresser après le travail.',
    days: [0, 1, 2, 3, 4, 5, 6],
  },
  {
    id: 'e22a7aa1-efe7-4c5e-ad29-4508af681d87',
    title: 'Cours de yoga en plein air',
    category: 'sport' as const,
    location: 'Berges du Rhône',
    distanceKm: 0.8,
    price: 8,
    duration: '1h',
    description: 'Séance collective face au fleuve, tapis fournis. Tous niveaux bienvenus.',
    days: [2, 4, 6],
  },
  {
    id: 'c96ecdc5-0441-4fe6-8455-ef934bd5482c',
    title: 'Exposition « Lumières » — Musée des Confluences',
    category: 'culture' as const,
    location: 'Confluence',
    distanceKm: 3.4,
    price: 12,
    duration: '2h',
    description:
      "Un parcours immersif sur la lumière dans l'art et la science, jusqu'en septembre.",
    days: [0, 2, 3, 4, 5, 6],
  },
  {
    id: '5c26c632-a16a-4d77-a8d8-1580ae54877c',
    title: 'Marché nocturne de la Croix-Rousse',
    category: 'evenements' as const,
    location: 'Croix-Rousse',
    distanceKm: 2.1,
    price: 0,
    duration: 'Variable',
    description: 'Producteurs locaux, food trucks et musique live tous les jeudis soir.',
    days: [4],
  },
  {
    id: 'a52f3a6c-91ef-41e0-af05-5d848832e9e9',
    title: 'Séance bloc & escalade',
    category: 'sport' as const,
    location: 'Gerland',
    distanceKm: 4.0,
    price: 15,
    duration: '1h30',
    description:
      "Salle d'escalade indoor avec zones débutant et confirmé, prêt de matériel inclus.",
    days: [0, 1, 2, 3, 4, 5, 6],
  },
  {
    id: 'b7fec167-1126-4b71-a3ba-f13034453f32',
    title: 'Balade à vélo le long du canal',
    category: 'nature' as const,
    location: 'Vaise',
    distanceKm: 5.0,
    price: 0,
    duration: '2h',
    description: 'Piste cyclable ombragée, idéale pour une sortie en groupe ou en solo.',
    days: [0, 1, 2, 3, 4, 5, 6],
  },
  {
    id: '8c2be6a4-82b1-4d77-9a4c-52b7531d11a4',
    title: 'Concert de jazz au Sucre',
    category: 'evenements' as const,
    location: 'Confluence',
    distanceKm: 3.4,
    price: 18,
    duration: '3h',
    description: 'Scène montante lyonnaise, ambiance intimiste sur les toits de la Sucrière.',
    days: [5, 6],
  },
  {
    id: '40dc7bda-1103-4f5a-8ab4-da0e212bb2a0',
    title: 'Atelier poterie entre amis',
    category: 'culture' as const,
    location: 'Part-Dieu',
    distanceKm: 2.8,
    price: 25,
    duration: '2h',
    description: 'Initiation au tour de potier, repartez avec votre création.',
    days: [6],
  },
];

async function main() {
  for (const activity of ACTIVITIES) {
    await prisma.activity.upsert({
      where: { id: activity.id },
      create: activity,
      update: activity,
    });
  }
  console.log(`Seeded ${ACTIVITIES.length} activities.`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
