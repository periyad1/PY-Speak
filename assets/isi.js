'use strict';
// Isi pelajaran. Semua teks ditulis sendiri untuk PY-Speak.
const ISI = {
  topik: [
    ['My week so far', 'Mingguku sejauh ini'], ['Food I grew up with', 'Makanan masa kecilku'],
    ['A place I want to visit', 'Tempat yang ingin kukunjungi'], ['Technology I use every day', 'Teknologi yang kupakai tiap hari'],
    ['Traffic and getting around', 'Lalu lintas dan perjalanan'], ['A film or series I liked', 'Film atau serial yang kusuka'],
    ['Teaching and learning', 'Mengajar dan belajar'], ['A problem I solved recently', 'Masalah yang baru kuselesaikan'],
    ['Plans for next year', 'Rencana tahun depan'], ['Work and rest', 'Kerja dan istirahat']
  ],
  peran: [
    { j: ['Job interview', 'Wawancara kerja'], s: 'A job interview for a position the learner chooses in the first answer.', a: 'the candidate', g: 'a friendly but thorough interviewer' },
    { j: ['Project meeting', 'Rapat proyek'], s: 'A weekly project meeting. One task is late and the team must agree on a new plan.', a: 'the project lead', g: 'a colleague who is worried about the deadline' },
    { j: ['Airport check-in', 'Lapor masuk di bandara'], s: 'Checking in for an international flight. The bag is slightly too heavy.', a: 'the passenger', g: 'the check-in agent' },
    { j: ['Hotel problem', 'Masalah di hotel'], s: 'The hotel room is not what was booked, and the guest asks for a solution.', a: 'the guest', g: 'the receptionist' },
    { j: ['Ordering dinner', 'Memesan makan malam'], s: 'Ordering dinner at a restaurant and asking about ingredients.', a: 'the customer', g: 'the waiter' },
    { j: ['Seeing a doctor', 'Ke dokter'], s: 'A clinic visit abroad for a mild cold. Practise describing how you feel. Do not give real medical advice.', a: 'the patient', g: 'the doctor' },
    { j: ['Agreeing a price', 'Menyepakati harga'], s: 'Negotiating price and delivery time for equipment.', a: 'the buyer', g: 'the supplier' },
    { j: ['Meeting a neighbour', 'Bertemu tetangga'], s: 'Small talk with a new neighbour abroad.', a: 'the new resident', g: 'the neighbour' }
  ],
  akademik: [
    { k: 'sidang', j: ['Dissertation defense', 'Sidang disertasi'], d: ['Examiners question your research', 'Penguji menanyai penelitianmu'],
      s: 'An oral dissertation defense. Ask one probing question at a time about motivation, research gap, novelty, method choice, validity, limitations and contribution. Follow up on weak or vague answers.', a: 'the doctoral candidate', g: 'an examiner on the committee' },
    { k: 'konferensi', j: ['Conference Q&A', 'Tanya jawab konferensi'], d: ['Short questions after your talk', 'Pertanyaan singkat setelah presentasi'],
      s: 'The question session after a conference talk. Ask short, realistic audience questions, sometimes slightly unclear so the speaker must ask for clarification.', a: 'the speaker', g: 'a different audience member each time' },
    { k: 'jelaskan', j: ['Explain it simply', 'Jelaskan dengan sederhana'], d: ['Tell a non-expert about your work', 'Ceritakan ke orang awam'],
      s: 'The learner explains the research to an intelligent person from another field. Ask when a term is unexplained.', a: 'the researcher', g: 'a curious non-expert' },
    { k: 'presentasi', j: ['Practise a presentation', 'Latihan presentasi'], d: ['Present section by section', 'Presentasi bagian demi bagian'],
      s: 'A rehearsal. Ask for one section at a time: opening, problem, method, results, conclusion. After each section comment briefly on signposting and clarity, then ask for the next.', a: 'the presenter', g: 'a presentation coach' }
  ],
  bacaan: [
    { j: 'Why we forget names', t: 'Many people remember a face but lose the name within seconds. One reason is that a name tells us very little. If you hear that a man is a baker, you may picture bread, an oven and an early morning. If you hear that his name is Baker, you get no picture at all.\n\nAttention matters too. When we meet someone, we are often thinking about what to say next, so the name never really enters our memory.\n\nA simple habit can help. Repeat the name aloud, use it once in the conversation, and connect it with something you can see.' },
    { j: 'The quiet value of walking meetings', t: 'Some teams have replaced part of their meetings with a walk. Two people leave the office, choose a route and discuss one question on the way.\n\nSupporters say that walking side by side feels less formal than sitting across a table, so people speak more openly. It also gives everyone a break from the screen.\n\nThe idea has limits. It is hard to take notes, and it does not suit large groups or people who find walking difficult. For a short talk about a single problem, however, it may be worth trying.' },
    { j: 'Should cities plant more trees?', t: 'On a hot afternoon, a street with trees feels very different from one without them. Leaves block direct sunlight, and water leaving the leaves cools the air around them.\n\nTrees also bring costs. Young trees need water and care for several years. Roots can lift pavements, and branches must be cut away from power lines.\n\nCity planners therefore have to choose carefully: which streets need shade most, which species will survive there, and who will look after them once the planting ceremony is over.' }
  ],
  minat: [['Technology', 'Teknologi'], ['Science', 'Sains'], ['Work', 'Pekerjaan'], ['Travel', 'Perjalanan'], ['Food', 'Makanan'], ['Sports', 'Olahraga'], ['Culture', 'Budaya'], ['Family', 'Keluarga']],
  level: [['A2', 'Basic', 'Dasar'], ['B1', 'Intermediate', 'Menengah'], ['B2', 'Upper intermediate', 'Menengah atas'], ['C1', 'Advanced', 'Mahir']]
};
