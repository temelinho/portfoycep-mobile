// Invented listings of the demo agents, with the appointments, offers,
// customers and requests around them. The fields are those of
// docs/04-database-design.md.
import { readFileSync } from 'node:fs';

const hour = 60 * 60 * 1000;
const day = 24 * hour;

// Numbers of the demo listings. A new listing of the app gets a random number.
const firstNumber = 90000001;
export const isDemoNumber = (id) => /^900000\d\d$/.test(id);

const customers = [
  ['Cem Aslan', 'cem.aslan'],
  ['Derya Uçar', 'derya.ucar'],
  ['Hakan Sezer', 'hakan.sezer'],
  ['İrem Bulut', 'irem.bulut'],
  ['Levent Ateş', 'levent.ates'],
];

// status, agent, owner, for sale or rent, type, rooms, m², price, district,
// neighbourhood, title, photos, features, days since it was published
const sale = 'for_sale';
const rent = 'for_rent';
const listings = [
  ['published', 1, 1, sale, 'apartment', '3+1', 145, 4250000, 'battalgazi', 'Niyazi', 'Merkezde geniş 3+1 daire', ['apartment_1', 'living_1', 'kitchen_1', 'bedroom_1'], ['elevator', 'natural_gas', 'balcony'], 24],
  ['published', 1, 2, sale, 'villa', '5+2', 320, 14900000, 'yesilyurt', 'Gedik', 'Havuzlu müstakil villa', ['villa_1', 'living_2', 'kitchen_2', 'bedroom_2'], ['pool', 'garden', 'closed_parking', 'fireplace'], 21],
  ['published', 2, 1, rent, 'apartment', '2+1', 95, 18500, 'battalgazi', 'Çarşı', 'Çarşıya yakın kiralık 2+1', ['apartment_3', 'living_2', 'kitchen_2'], ['natural_gas', 'steel_door'], 18],
  ['published', 2, 3, sale, 'apartment', '4+1', 185, 6750000, 'yesilyurt', 'Bostanbaşı', 'Site içinde 4+1 aile dairesi', ['apartment_4', 'living_3', 'kitchen_1', 'bedroom_1'], ['elevator', 'closed_parking', 'playground', 'security'], 16],
  ['published', 3, 4, sale, 'detached', '4+1', 210, 7800000, 'battalgazi', 'Orduzu', 'Bahçeli müstakil ev', ['house_1', 'living_1', 'kitchen_2'], ['garden', 'terrace', 'open_parking'], 14],
  ['published', 3, 2, rent, 'office', null, 110, 32000, 'battalgazi', 'Fuzuli', 'Cadde üzerinde kiralık ofis', ['office_1'], ['elevator', 'air_conditioning', 'generator'], 12],
  ['published', 4, 5, sale, 'land', null, 850, 3100000, 'yesilyurt', 'Topsöğüt', 'İmarlı köşe arsa', ['land_1'], [], 11],
  ['published', 4, 1, rent, 'shop', null, 75, 27500, 'battalgazi', 'İstiklal', 'İşlek caddede kiralık dükkân', ['shop_1'], ['air_conditioning'], 9],
  ['published', 5, 3, sale, 'apartment', '3+1', 138, 4650000, 'battalgazi', 'Hasan Varol', 'Yeni binada 3+1 satılık daire', ['apartment_2', 'living_3', 'kitchen_2', 'bedroom_2'], ['elevator', 'insulation', 'parquet'], 7],
  ['published', 5, 4, rent, 'apartment', '1+1', 60, 14000, 'yesilyurt', 'Cevatpaşa', 'Eşyalı 1+1 kiralık daire', ['apartment_5', 'living_2'], ['furnished', 'elevator', 'natural_gas'], 5],
  ['published', 6, 5, sale, 'villa', '6+2', 410, 21500000, 'yesilyurt', 'Yakınca', 'Manzaralı lüks villa', ['villa_2', 'living_3', 'kitchen_1', 'bedroom_1'], ['pool', 'garden', 'security', 'closed_parking'], 4],
  ['published', 6, 2, sale, 'shop', null, 120, 8900000, 'yesilyurt', 'Tecde', 'Kiracılı yatırımlık dükkân', ['shop_2'], ['generator'], 3],
  ['published', 7, 1, sale, 'apartment', '2+1', 102, 3350000, 'battalgazi', 'Başharık', 'Okula yakın 2+1 daire', ['apartment_6', 'living_1', 'kitchen_1'], ['balcony', 'natural_gas'], 2],
  ['published', 7, 3, sale, 'land', null, 2400, 2750000, 'akcadag', 'Kepez', 'Yola cepheli yatırımlık arazi', ['land_2'], [], 1],
  ['passive', 2, 4, sale, 'detached', '3+1', 160, 5400000, 'battalgazi', 'Karakavak', 'Tadilatlı 3+1 müstakil ev', ['house_2', 'living_2'], ['garden'], 27],
  ['draft', 3, 5, rent, 'apartment', '3+1', 130, 21000, 'yesilyurt', 'Çilesiz', 'Ebeveyn banyolu kiralık 3+1', ['apartment_4'], ['ensuite'], null],
  ['sold', 1, 2, sale, 'apartment', '3+1', 140, 4100000, 'battalgazi', 'Zafer', 'Parka bakan 3+1 daire', ['apartment_5', 'living_1'], ['balcony', 'elevator'], 25],
  ['sold', 5, 3, sale, 'villa', '4+1', 260, 11200000, 'yesilyurt', 'Gedik', 'Taş cepheli bahçeli villa', ['villa_3', 'living_3'], ['garden', 'fireplace'], 23],
  ['rented', 4, 1, rent, 'apartment', '2+1', 90, 16500, 'battalgazi', 'Hidayet', 'Asansörlü kiralık 2+1 daire', ['apartment_6', 'kitchen_1'], ['elevator'], 19],
];

// Listing (1 is the first), customer, and the steps: type, amount, hours ago.
const offers = [
  [1, 1, [['offer', 3900000, 52, 'Peşin ödeyebilirim.'], ['counter', 4150000, 30], ['offer', 4000000, 5]]],
  [1, 2, [['offer', 4050000, 20]]],
  [2, 3, [['offer', 13750000, 70, 'Krediyle alacağım.'], ['counter', 14500000, 26]]],
  [4, 4, [['offer', 6400000, 96], ['reject', 6400000, 72, 'Mal sahibi bu tutarın altına inmiyor.']]],
  [5, 5, [['offer', 7350000, 9]]],
  [9, 1, [['offer', 4400000, 40], ['withdraw', 4400000, 28]]],
  [11, 4, [['offer', 20000000, 15, 'Takas değerlendirilir mi?']]],
  [17, 2, [['offer', 3850000, 130], ['counter', 4000000, 100], ['approve_counter', 4000000, 60], ['accept', 4000000, 3]]],
  [18, 5, [['offer', 11000000, 200], ['accept', 11000000, 150]]],
  [19, 3, [['offer', 16500, 8], ['accept', 16500, 2]]],
];

// Listing, customer, days from today, hour, status, reason or note
const visits = [
  [1, 1, 1, 11, 'approved'],
  [2, 3, 1, 14, 'pending'],
  [4, 4, 2, 10, 'approved'],
  [5, 5, 2, 15, 'pending'],
  [9, 1, 3, 13, 'approved'],
  [11, 4, 4, 16, 'pending'],
  [13, 2, 5, 9, 'approved'],
  [17, 2, 0, 10, 'completed', 'Kabulden önce daireyi son kez gezdi.'],
  [19, 3, 0, 9, 'completed', 'Hemen taşınmak istiyor.'],
  [18, 5, -8, 11, 'completed', 'İkinci kez eşiyle gezdi.'],
  [2, 1, -5, 15, 'completed', 'Fiyatı yüksek buldu.'],
  [4, 4, -4, 14, 'rejected', 'O saatte başka bir randevum var.'],
  [5, 2, -2, 12, 'cancelled', 'Programım değişti.'],
];

// Agent, customer who uses the app or a name, and the notes.
const book = [
  [1, 1, ['Peşin alım yapabilir, 4 milyonun altını istiyor.']],
  [1, 2, ['Parka yakın daire aradı, Zafer Mahallesi için anlaştık.']],
  [5, 5, []],
  [1, 'Nihal Ergin', ['Emekli, asansör şart.', 'Cuma günü aranacak.']],
  [2, 'Tuncay Bozkurt', ['Kiralık için 20.000 TL üst sınırı var.']],
  [3, 'Seda Yalçın', []],
];

const requests = [
  [1, 1, 'active', sale, 'apartment', 'battalgazi', 3500000, 4500000, 3],
  [3, 1, 'active', sale, 'villa', null, 0, 15000000, 4],
  [4, 1, 'active', sale, 'apartment', null, 4000000, 7000000, 3],
  [2, 1, 'paused', rent, 'apartment', 'yesilyurt', 0, 20000, 1],
];

const offerStatus = {
  offer: 'pending',
  counter: 'countered',
  approve_counter: 'pending',
  accept: 'accepted',
  reject: 'rejected',
  withdraw: 'withdrawn',
};

const photo = (name) =>
  readFileSync(new URL(`./demo_photos/${name}.jpg`, import.meta.url));

// Returns the documents by path. [city] comes from locations.json.
export function portfolioDocuments({
  officeId, cityId, city, agents, owners, nextPhone, addUser, now,
}) {
  const documents = {};
  const ago = (hours) => new Date(now - hours * hour);
  const uidOf = (number) => `demo-customer-${number}`;
  const placeOf = (name) => {
    const district = city.districts.find(({ id }) => id === `${cityId}-${name}`);
    return { districtId: district.id, districtName: district.name };
  };
  // Whole hours in Turkey (UTC+3).
  const today = Math.floor((now + 3 * hour) / day) * day - 3 * hour;
  const people = customers.map(([fullName, mail], index) => {
    const phone = nextPhone();
    addUser(uidOf(index + 1), {
      fullName, email: `${mail}@example.com`, phone, days: 29 - index, role: 'customer',
    });
    return { uid: uidOf(index + 1), fullName, phone };
  });

  const properties = listings.map((row, index) => {
    const [status, agentNumber, ownerNumber, transactionType, propertyType, roomLayout,
      areaM2, price, district, quarter, title, photos, featureIds, days] = row;
    const id = `${firstNumber + index}`;
    const agent = agents[agentNumber - 1];
    const owner = owners[ownerNumber - 1];
    const isClosed = status === 'sold' || status === 'rented';
    const accepted = offers.find(([number, , steps]) =>
      number === index + 1 && steps.at(-1)[0] === 'accept');
    const publishedAt = days === null ? null : ago(days * 24);
    const closedAt = isClosed ? ago(accepted[2].at(-1)[2]) : null;

    const changes = [];
    if (publishedAt) changes.push(['draft', 'published', publishedAt]);
    if (status === 'passive') changes.push(['published', 'passive', ago(50)]);
    if (isClosed) changes.push(['published', status, closedAt]);
    changes.forEach(([oldValue, newValue, createdAt], change) => {
      documents[`activity_logs/${id}_${change + 1}`] = {
        officeId, actorId: agent.uid, actorName: agent.fullName, action: 'status',
        targetType: 'property', targetId: id, oldValue, newValue, note: null, createdAt,
      };
    });
    const createdAt = ago((days ?? 1) * 24 + 2);
    const property = {
      officeId,
      agentId: agent.uid,
      ownerId: owner.ownerId,
      status,
      transactionType,
      propertyType,
      title,
      description: `${quarter} Mahallesi'nde, ${areaM2} m² ${title.toLocaleLowerCase('tr')}. `
        + 'Ulaşımı kolay, hemen görülebilir. Ayrıntılar için randevu alabilirsiniz.',
      price,
      cityId,
      cityName: city.name,
      ...placeOf(district),
      areaM2,
      roomLayout,
      bedroomCount: roomLayout ? Number(roomLayout.split('+')[0]) : 0,
      featureIds,
      coverThumb: photo(`${photos[0]}_thumb`),
      imageCount: photos.length,
      revision: changes.length,
      acceptedOfferId: accepted ? `${id}_${uidOf(accepted[1])}` : null,
      publishedAt,
      closedAt,
      createdAt,
      updatedAt: changes.at(-1)?.[2] ?? createdAt,
    };
    documents[`properties/${id}`] = property;
    documents[`properties/${id}/property_private/details`] = {
      address: `${quarter} Mahallesi, Örnek Sokak No: ${index + 1}`,
      ownerName: owner.fullName,
      ownerPhone: owner.phone,
      internalNote: index % 4 === 0 ? 'Anahtar ofiste.' : null,
      updatedAt: createdAt,
    };
    photos.forEach((name, order) => {
      documents[`properties/${id}/property_images/${order}`] = { data: photo(name), order };
    });
    return { id, ...property };
  });

  const partiesOf = ({ id, title, agentId, ownerId }) => ({
    propertyId: id, propertyTitle: title, officeId, agentId, ownerId,
  });
  const contactOf = ({ fullName, phone }) => ({
    customerName: fullName, customerPhone: phone,
  });

  for (const [number, customerNumber, steps] of offers) {
    const property = properties[number - 1];
    const person = people[customerNumber - 1];
    const path = `offers/${property.id}_${person.uid}`;
    const [lastType, amount, lastHours] = steps.at(-1);
    const isOpen = ['pending', 'countered'].includes(offerStatus[lastType]);
    documents[path] = {
      ...partiesOf(property),
      customerId: person.uid,
      listPrice: property.price,
      status: offerStatus[lastType],
      amount,
      eventCount: steps.length,
      closeReason: lastType === 'reject' ? 'agent' : null,
      closedAt: isOpen ? null : ago(lastHours),
      createdAt: ago(steps[0][2]),
      updatedAt: ago(lastHours),
    };
    documents[`${path}/offer_private/contact`] = contactOf(person);
    steps.forEach(([type, value, hours, note], index) => {
      const isCustomer = ['offer', 'approve_counter', 'withdraw'].includes(type);
      documents[`${path}/offer_events/${index + 1}`] = {
        type,
        amount: value,
        actorId: isCustomer ? person.uid : property.agentId,
        actorRole: isCustomer ? 'customer' : 'agent',
        note: note ?? null,
        createdAt: ago(hours),
      };
    });
  }

  visits.forEach(([number, customerNumber, days, clock, status, text], index) => {
    const property = properties[number - 1];
    const person = people[customerNumber - 1];
    let startAt = today + days * day + clock * hour;
    // A visit of today may still be ahead when the script runs early.
    if (days === 0 && startAt + hour > now) startAt -= day;
    const id = `demo-appointment-${index + 1}`;
    const createdAt = ago(Math.max(6, (now - startAt) / hour + 48));
    documents[`appointments/${id}`] = {
      ...partiesOf(property),
      customerId: person.uid,
      customerRecordId: null,
      startAt: new Date(startAt),
      status,
      closeReason: ['rejected', 'cancelled'].includes(status) ? text : null,
      closedBy: status === 'rejected' ? property.agentId
        : status === 'cancelled' ? person.uid : null,
      createdAt,
      updatedAt: createdAt,
    };
    documents[`appointments/${id}/appointment_private/contact`] = contactOf(person);
    if (status === 'completed') {
      documents[`appointments/${id}/appointment_private/result`] = {
        note: text, updatedAt: new Date(startAt + hour),
      };
    }
    if (status === 'approved') {
      documents[`appointment_slots/${property.agentId}_${startAt / hour}`] = {
        agentId: property.agentId, appointmentId: id, startAt: new Date(startAt),
      };
    }
  });

  book.forEach(([agentNumber, who, notes], index) => {
    const agent = agents[agentNumber - 1];
    const person = typeof who === 'number' ? people[who - 1] : null;
    const id = person ? `${agent.uid}_${person.uid}` : `demo-client-${index + 1}`;
    const createdAt = ago(240 - index * 24);
    documents[`customers/${id}`] = {
      officeId,
      agentId: agent.uid,
      userId: person?.uid ?? null,
      fullName: person?.fullName ?? who,
      phone: person?.phone ?? nextPhone(),
      email: null,
      createdAt,
      updatedAt: createdAt,
    };
    notes.forEach((text, number) => {
      documents[`customers/${id}/customer_notes/demo-note-${number + 1}`] = {
        text, createdBy: agent.uid, createdAt: ago(90 - number * 40),
      };
    });
  });

  for (const [customerNumber, number, status, transactionType, propertyType, district,
    minPrice, maxPrice, minBedrooms] of requests) {
    documents[`customer_requests/${uidOf(customerNumber)}_${number}`] = {
      customerId: uidOf(customerNumber),
      status,
      transactionType,
      propertyType,
      cityId,
      cityName: city.name,
      ...(district ? placeOf(district) : { districtId: null, districtName: null }),
      minPrice,
      maxPrice,
      minBedrooms,
      createdAt: ago(100),
      updatedAt: ago(100),
    };
  }

  // Answers to invitations are read by the office owner (K56).
  for (const number of [6, 7]) {
    const agent = agents[number - 1];
    const sourceId = `demo-agent-invitation-${number}`;
    documents[`notifications/${sourceId}_invitation_accepted_${officeId}`] = {
      recipientId: officeId,
      type: 'invitation_accepted',
      sourceType: 'invitation',
      sourceId,
      params: { subject: agent.fullName, startAt: null, amount: null },
      actorId: agent.uid,
      isRead: false,
      createdAt: ago((9 - number) * 20),
    };
  }

  return documents;
}
